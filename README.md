# RobloxForge

AI-first, open-source Roblox game development framework for humans and AI agents.

**Status: early foundation (0.1.0).** The starter modules are implemented, but Studio playtesting is still pending. Do not treat this as a production-ready game.

## Quick start
1. Install [Roblox Studio](https://create.roblox.com/) and [Rojo](https://rojo.space/docs/).
2. Clone this repository: `git clone https://github.com/K1LAS1K/RobloxForge.git`.
3. Enter the repository and run `rojo build -o RobloxForge.rbxl`.
4. Open the generated file in Studio and press Play. The server smoke test runs only in Studio; inspect Output.
5. For live editing, run `rojo serve` and connect the Rojo Studio plugin.

For AI agents: read [AGENTS.md](AGENTS.md), then [registry.json](registry.json), and use the module contracts in [docs/modules.md](docs/modules.md). Never assume a planned module exists.

## Available now
- Server-side inventory with capacity, integer counts, atomic add/remove and snapshots.
- Server-side XP and level calculations.
- Per-player/action token-bucket rate limiting.
- Rojo starter project and Studio smoke test.
- Machine-readable module registry and source intake policy.

## Roadmap
See [docs/roadmap.md](docs/roadmap.md) and [docs/source-research.md](docs/source-research.md). Contributions should be original or have documented compatible licensing. The game archives are not included.

MIT license for original RobloxForge code. External projects and assets retain their own rights.

## Developer and AI knowledge base
Start at [knowledge/README.md](knowledge/README.md) for reviewed sources, engine guidance, game-mechanic research and community tooling. The [source registry](knowledge/sources.json) distinguishes inventory, partial static inspection and runtime validation. Research entries are not installed game modules.

## Self-contained asset and code library
- [assets/](assets/README.md): actual local OBJ meshes, WAV effects, animation keyframes and native script-free Roblox models.
- [library/](library/README.md): locally stored reviewed code, including attributed MIT examples.
- [knowledge/asset-ids.json](knowledge/asset-ids.json): documented Roblox IDs, separate from offline files; permissions and availability must be verified.
- [knowledge/game-development.md](knowledge/game-development.md): genre-neutral implementation recipes.
Prefer checked-in content over external dependency links. Assets are not automatically loaded into the starter place.
