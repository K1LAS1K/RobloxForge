# Full direct-place static survey

This supersedes the earlier sample coverage in place-audit.md, which is retained as a historical report. All 814 direct .rbxl/.rbxlx files in the five game-containing uploads were attempted. The creator-docs place-like files are Git LFS pointers, not actual places. Nested archives were not expanded. No game or script was executed.

Pass 1: LZ4 or uncompressed binary INST/PROP records and XML Item/Properties parsing, 757 successes, 57 errors. Pass 2: Zstandard support recovered 33; replacing XML-disallowed numeric character references with U+FFFD in the analysis copy recovered 24. Original ZIP entries were not changed. This recovered all 814 direct files; source encodings other than plain string may be missed, and empty or unsupported source is not verified.

| Archive | Places parsed | Script instances | Nonempty readable Source |
|---|---:|---:|---:|
| old-levels | 31 | 1532 | 1404 |
| roblox-games | 5 | 328 | 328 |
| additive-game | 1 | 17 | 17 |
| packt-examples | 2 | 29 | 29 |
| uncopylocked-library | 775 | 215253 | 212692 |
| Total | 814 | 217159 | 214470 |

Counts include duplicated historical games across archives. The difference of 2689 instances is not a count of malicious scripts: source may be empty, inaccessible or unsupported.

## Review signals
Searches matched literal numeric require, loadstring, HttpService, InsertService/LoadAsset, legacy calls and gameplay keywords. Counts are scripts matching each regex; they overlap and may include comments or safe code. They cannot establish exploitability or malicious intent, and can miss obfuscated/indirect behavior. A static result is not runtime verification.

| Source | External/dynamic/HTTP | Numeric require | Dynamic evaluation | Asset insert |
|---|---:|---:|---:|---:|
| old-levels | 41 | 0 | 41 | 3 |
| roblox-games | 6 | 0 | 0 | 1 |
| additive-game | 0 | 0 | 0 | 0 |
| packt-examples | 0 | 0 | 0 | 2 |
| uncopylocked-library | 855 | 174 | 350 | 638 |

In the large archive, gameplay pattern counts: combat 8562, NPC 4843, UI 6869, network 1836, inventory 2581, rounds 74, data 280, world 242, checkpoint 346, economy 16832 and legacy 167471. Use these for research prioritization, not verified module labels.

The machine-readable [full-static-scan.json](full-static-scan.json) has per-folder counts. The individual full scan log is not committed in this update; neither every script nor every dependency has received a semantic review.

## Local-first remediation
- Do not import full places solely because parsing succeeds. Inspect source, dependency and license separately; unknown rights cannot be fixed by deleting suspicious code.
- For static models, rebuild only from allowlisted properties, with new references, no inherited scripts, constraints, packages, tags, asset IDs, external dependencies or callbacks.
- For code, replace external loading with reviewed local dependencies; replace client-authoritative writes with server verification. Remove risky dynamic evaluation rather than attempting to preserve opaque behavior. Test isolated variants before promoting.
- 7117 files in creator-docs snapshot are Git LFS pointers, including sample models and audio. These are not assets and cannot be imported from the provided ZIP. Store original replacements or obtain authorized real bytes.

## Extracted example
Five primitive model groups from the first matching Crossroads Model instances were reviewed and reconstructed into assets/models/legacy-crossroads/. See local provenance, original MIT license and asset manifest. No script, mesh, decal, sound or external dependency is carried into these models.
