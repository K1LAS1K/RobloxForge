# Control Arena

Original casual two-team control-point game source (MIT). Blue and Red each have capacity eight. With at least one member per team, an eight-second intermission precedes a 90-second round. Stand inside the center pad alone as a team for three uninterrupted sampled seconds to capture it; then earn one point per uninterrupted held second. Contested or empty occupancy resets capture and score progress, but not ownership. First to 15 or highest unique score at timeout wins; tied score is a draw. An eight-second results phase precedes another round. If a team becomes empty during play the match aborts. No custom remotes, weapons, purchases or persistent rewards.

Build from the repository root:

    rojo build templates/control-arena/default.project.json -o ControlArena.rbxlx

Open the result in Studio and start a local server with two players. The template uses engine Teams, team spawn pads, server-sampled character occupancy and replicated attributes for the HUD. The generic spawn is available for spectators; players may initially spawn there before team assignment. Players can join mid-round. This is a casual example, not competitive anti-cheat: server-observed positions may be influenced by client network ownership, and there is no movement validation, combat or spectator collision isolation. A capped sample interval means scoring may run slower during server stalls.

## Studio acceptance (pending)

- Two players receive opposite teams and the match starts after intermission.
- Exclusive presence captures and scores; contested/empty zones never score.
- Leaving a team empty aborts; rejoining permits another round.
- Both score-limit and timeout/draw paths display results and restart.
- Death/respawn and join-in-progress do not create phantom occupants.
- HUD remains readable on narrow screens; team spawn behavior works.

CI checks pure logic, source wiring and script syntax, not engine execution.
