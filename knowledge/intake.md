# Source intake and review protocol

When the project owner shares useful Roblox material in this conversation, preserve its reviewed findings here. Keep a source record with identifier, upstream if known, snapshot name, license evidence, file counts, paths, inspection scope and outstanding work.

1. Inventory archive without executing files. Check sizes, nesting, paths and license/README. Do not extract blindly. Avoid zip bombs and path traversal.
2. For source code, read actual functions and trace authority, dependencies, state mutations, errors and lifecycle. Separate design patterns from unsafe historical practices.
3. For .rbxl/.rbxlx/.rbxm/.rbxmx, parse offline using a trusted format reader; inspect script classes, names, source, hierarchy and external dependencies where possible. Keep a per-file audit. Binary source extraction is not the same as full semantic review. Flag parsing failures and inaccessible source.
4. Look for external numeric require, dynamic evaluation, HTTP, unknown assets, hidden or disabled scripts, server/client boundary mistakes, obsolete APIs and excessive privileges. Keyword matches are leads, not malware verdicts.
5. Check the license of each imported item including third-party assets. If rights are unclear, save only factual summaries, references and original design notes. Keep notices for permitted code and attribution for adapted CC BY material. Do not relicense external material by implication.
6. Write concise mechanic contracts: inputs, authority, state transitions, failure modes, dependency, tests, performance and accessibility. Mark candidates as planned until implemented. Verify API against official documentation.
7. Before runtime testing, use a reviewed isolated local test place, not a production experience. Disable unnecessary access, avoid live DataStore/purchase calls, do not publish unknown content.
8. Record exactly what was read or tested, errors, remaining coverage and next actions. Update sources.json, index and mechanic candidates. Commit with a clear message.

Review states: inventoried, static-sample, static-scan, semantic-review, runtime-tested. Scope is per artifact, not a blanket certification. Static-scan only means automated text/structure inspection.
