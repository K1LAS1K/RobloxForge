# Independent gameplay kit
Original RobloxForge MIT, inspired by common gameplay needs identified in the uploaded Obby and Battle Royale examples, without copying their runtime code.
| Module | API | Authority |
|---|---|---|
| WeightedPool | new(entries), pick(pool, unitRandom) | Server for loot and rewards; client only for cosmetics |
| CheckpointState | new(maximum,last?), advance(state,next), reset(state) | Server; validate character proximity and stage identity before calling |
| SpectatorRoster | normalize(ids,selfId?), step(ids,current,direction) | Client camera selection; server determines eligible players |
| CosmeticEffects | emit(part,amount), tracer(container,origin,target,color,lifetime) | Client cosmetics only; never determines hits or damage |
Copy individual modules to the appropriate project, not the whole library. The caller owns lifecycle, data storage, authenticated inputs and remote setup. The tracer has a 128 active-effect cap and 500-stud length cap. No asset downloads or privileged APIs.
Pure test candidate: `luau library/gameplay-kit/GameplayKit.spec.luau`. CosmeticEffects requires Studio. Neither Luau CLI nor Studio was available in the editing environment; verification pending.
