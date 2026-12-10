--!strict
-- Original RobloxForge MIT. Deterministic bounded trip simulation.
local Trip={}
export type State={distance:number,lateral:number,velocity:number,phase:string,elapsed:number,target:number}
local function finite(n:number):boolean return n==n and math.abs(n)<math.huge end
function Trip.new(target:number):State
    assert(type(target)=="number" and finite(target) and target>=100 and target<=100000)
    return {distance=0,lateral=0,velocity=0,phase="driving",elapsed=0,target=target}
end
function Trip.step(s:State,dt:number,steer:number):boolean
    if s.phase~="driving" or type(dt)~="number" or not finite(dt) or dt<=0 or type(steer)~="number" or not finite(steer) then return false end
    dt=math.min(dt,.25);steer=math.clamp(steer,-1,1)
    while dt>0 and s.phase=="driving" do
        local h=math.min(dt,1/60);dt-=h
        local drift=2+math.sin(s.elapsed*.3)*1.5
        s.velocity=math.clamp(s.velocity+(steer*18+drift-s.velocity*2)*h,-9,9)
        s.lateral+=s.velocity*h
        s.distance=math.min(s.target,s.distance+20*h);s.elapsed+=h
        if math.abs(s.lateral)>12 then s.phase="crashed"
        elseif s.distance>=s.target then s.phase="finished" end
    end
    return true
end
return Trip
