--!strict
-- Original RobloxForge MIT. Pure server-owned match state.
local Match={}
export type Team="Red"|"Blue"
export type State={red:number,blue:number,target:number,round:number,phase:string,winner:Team?}
function Match.new(target:number):State
    assert(type(target)=="number" and target>=1 and target<=25 and target%1==0)
    return {red=0,blue=0,target=target,round=1,phase="playing",winner=nil}
end
function Match.goal(state:State,team:Team,round:number):boolean
    if state.phase~="playing" or round~=state.round or (team~="Red" and team~="Blue") then return false end
    if team=="Red" then state.red+=1 else state.blue+=1 end
    if state.red>=state.target or state.blue>=state.target then state.winner=team;state.phase="finished" else state.phase="resetting" end
    return true
end
function Match.restart(state:State):boolean
    if state.phase=="playing" then return false end
    if state.phase=="finished" then state.red=0;state.blue=0;state.winner=nil end
    state.round+=1;state.phase="playing";return true
end
return Match
