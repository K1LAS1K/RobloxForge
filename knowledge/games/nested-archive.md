# Nested battle royale archive — second-pass review

Source: supplied Biggest_Uncopylocked_Roblox_Games_Library-main.zip, 2018/Brickbattle Royale(Rudimentality) - Ruddev's Battle Royale.zip. No repository-wide redistribution permission was observed. Do not ship original files or scripts without item-specific rights.

All four previously unreviewed binary places were parsed locally using INST/PROP string properties, without running Roblox. All 446 script instances had nonempty readable source. This adds four places to the earlier 814 direct-place survey, for 818 reviewed place entries (not necessarily unique games).

| Place | Scripts | Network | HttpService/HTTP | Dynamic eval | Asset loading | DataStore | Legacy physics |
|---|---:|---:|---:|---:|---:|---:|---:|
| Main Menu | 71 | 16 | 2 | 0 | 0 | 2 | 2 |
| Main Game | 174 | 30 | 2 | 0 | 0 | 2 | 2 |
| Test Zone | 198 | 32 | 3 | 1 | 1 | 2 | 4 |
| RBR Animation | 3 | 0 | 0 | 0 | 0 | 0 | 0 |

Signals are counts of scripts matching regexes, not confirmed vulnerabilities. Manual review of matching external calls distinguished GUID generation (not network traffic) from actual requests.

## Confirmed risky behavior in reviewed source
- Test Zone, LocalScript named test, 132500 decoded characters: two dynamic execution paths load external code (one HTTP response, one remote asset's Source). Remove the entire untrusted debug/executor script from any derivative, not just a matching line. Do not run or fetch its payload. This is unsafe execution behavior, not proof of the author's intent.
- Main Game and Test Zone, Script DebugScript: identical code calls a third-party IP geolocation endpoint from a RemoteFunction. Remove the endpoint and remote; use bounded server-owned diagnostic counters instead. No reason to expose externally sourced server IP/location data to ordinary clients.
- Menu MainScript and SquadScript, and game SquadScript: HttpService matches include GenerateGUID, which does not make an external HTTP request. Do not classify these as malware based on that keyword. Review squad invite, leader, pin, queue and membership authorization separately.

## Reusable design ideas
Party membership, leader-only team actions, lobby queueing, ready checks, match state and spectator behavior. Original modules should use server-owned state, bounded membership and explicit remote schemas. No original nested game code or assets redistributed in this commit. RBR Animation has no matching signals, but its keyframes and rights remain unreviewed.

The offline binary audit core was executed against these four files. It is not a complete binary model editor, does not support every property encoding, and does not certify safety. Use a sandbox and maintained native decompression libraries; never execute imported scripts to determine safety.
