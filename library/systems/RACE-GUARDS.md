# Race guard primitives

RaceMotion.new(position,start,speed,burst,maxGap) observes trusted sampled XZ positions. A speed*dt allowance plus bounded carry permits short bursts without adding a fresh tolerance each sample. Invalid coordinates/time, excessive distance or gaps terminally invalidate the attempt. No vertical motion, physics, path or character ownership verification. Long server stalls or legitimate boosts may invalidate attempts; tune conservatively and never use this alone for bans.

RaceGateTiming.new(first,intervals,start) copies minimum travel times for 2–128 ordered gates. first applies only to the first gate of the first lap; intervals[id] applies thereafter, including lap wrap. pass(id,now) rejects wrong order, backward time or early arrival. Snapshot reports next gate and earliest time. No finish count; compose with RaceProgress. Both are private per-attempt, server-clock-only utilities. No persistence or Studio verification.
