# RobloxForge agent guide

## Workflow
1. Read registry.json and docs/modules.md. Only entries marked implemented exist; check verification status separately.
2. Locate the server/shared/client boundary in default.project.json. Choose the smallest compatible modules; do not invent paths or APIs.
3. Implement game-specific composition in a separate project or example, not by hardcoding gameplay into generic modules.
4. Treat all RemoteEvent/RemoteFunction data as hostile. Validate type, bounds, ownership, authorization, distance where applicable, and rate. Never accept client-provided currency, damage, XP or inventory state.
5. Keep private state and write operations on the server. Replicate only required views. Clean up player state and connections on removal.
6. Test happy paths and invalid inputs; run Rojo build and Studio server/client tests. Report exact commands and results. A build is not a gameplay test.
7. Do not import unreviewed Roblox place files, scripts, numeric require calls or asset IDs. Follow docs/source-research.md and preserve license notices.
8. Update registry, API documentation and tests together. Avoid destructive operations or publishing games without explicit approval.

## Definition of done
An implemented module has a narrow API, documented authority and failure modes, a reproducible smoke test, and no undocumented external dependencies. Mark verification as pending until executed.
