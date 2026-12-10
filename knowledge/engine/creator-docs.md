# Engine guidance and research navigation

Source: supplied creator-docs-main.zip, Roblox Corporation, [upstream](https://github.com/Roblox/creator-docs). Documentation CC BY 4.0 ([license](https://creativecommons.org/licenses/by/4.0/)); code MIT, separate LICENSE-CODE. Original summaries/implementation guidance based on selected guide headings and introductory content, not a full documentation mirror. Read the linked full guides before implementation. Links point to upstream paths, not verified latest revisions.

| Topic | Source file under content/en-us | RobloxForge implication |
|---|---|---|
| Multiplayer | [projects/client-server.md](https://github.com/Roblox/creator-docs/blob/main/content/en-us/projects/client-server.md) | Server owns canonical state; client is presentation and input. Explicit replication boundaries. |
| Security | [scripting/security/client-server-boundary.md](https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/security/client-server-boundary.md) | Validate context/permission, shape, values including nonfinite numbers, rate and interaction distance. Do not relay arbitrary client events. |
| Remote messages | [scripting/events/remote.md](https://github.com/Roblox/creator-docs/blob/main/content/en-us/scripting/events/remote.md) | Document event vs callback contracts, delivery semantics, limits and supported argument shapes. Avoid trusting client-provided state. |
| Persistence | [cloud-services/data-stores/best-practices.md](https://github.com/Roblox/creator-docs/blob/main/content/en-us/cloud-services/data-stores/best-practices.md) | Small fixed stores, one/few keys per player, buffered state, staggered saves, bounded retries, UpdateAsync, operations/data lifecycle. |
| Testing | [studio/testing-modes.md](https://github.com/Roblox/creator-docs/blob/main/content/en-us/studio/testing-modes.md) | Test client/server, multiple clients, devices, simulated network and scripted cases. |
| Performance | [performance-optimization/design.md](https://github.com/Roblox/creator-docs/blob/main/content/en-us/performance-optimization/design.md) | Set baseline low-end device, consider streaming, materials, duplication, transparency and script budgets from the start. |
| Large worlds | [workspace/streaming/index.md](https://github.com/Roblox/creator-docs/blob/main/content/en-us/workspace/streaming/index.md) | Handle instances streaming in/out; separate server truth from client presence; review model streaming modes. |
| NPC navigation | [characters/pathfinding.md](https://github.com/Roblox/creator-docs/blob/main/content/en-us/characters/pathfinding.md) | Plan navigation visualization, blocked-path recovery, material costs, modifiers, links and streaming compatibility. |

## API grounding for AI
The supplied archive has 1,267 YAML files (not all necessarily API classes) and 1,048 Markdown files. Build a searchable metadata index rather than hallucinating method names or importing all media. Verify class/member, parameters, security, thread safety, deprecation and availability against exact current API reference before use. Store source path and version with each indexed record. This index is planned, not implemented.

## Release checklist (original proposed policy)
- Test invalid remote inputs, NaN/infinity, permission and spam; verify server authority.
- Simulate two players, disconnect/reconnect, streaming absence and slow networks.
- Exercise persistence failure without overwriting live player data; test migrations in a separate environment.
- Profile representative mobile hardware and document budgets; use measured results, not promises.
- Verify touch, keyboard and gamepad UI; measure actual behavior before claiming support.
