# Checkpoint Rally

Original MIT on-foot timed course. Start via the green proximity prompt, run through numbered gates in order for two laps, and finish within 150 seconds. Personal bests, finish counts and top five times are server-local and reset on leave. Death or character replacement cancels the attempt; restart is allowed at the start pad. Up to 32 admitted players. No RemoteEvents, vehicles, persistent rewards or third-party assets.

Build: `python forge.py place --example checkpoint-rally --output CheckpointRally.rbxlx`.

The server samples expected gate overlap at about 10 Hz and checks alive state, character identity, prompt proximity and a minimum gate interval. Server-observed character positions do not prove legitimate movement; a client-controlled character may teleport or skip traversal. This is a casual demo, not a competitive anti-cheat system. Ranking uses negative integer milliseconds with deterministic ephemeral actor-ID tie breaks. Studio acceptance pending: single/multi-client starts, correct and incorrect gate order, two laps, restart, timeout, death, disconnect, best times and HUD layout.

3.9 adds conservative sampled horizontal movement budgets (24 studs/sec, 10 studs burst, 2s maximum sample gap) and course-derived minimum gate intervals. A violation cancels only the attempt and shows a reason; no punishment. These intentionally simple checks may reject legitimate movement or lag and may miss manipulated paths. They are not competitive anti-cheat. Studio calibration pending.
