local Wave=require("../gameplay/WavePlan")
local Director=require("./WaveDirector")
local Target=require("../combat/TowerTarget")
local V=require("../combat/Vitality")
local Cooldowns=require("./Cooldowns")
local plan=Wave.plan(1)
local d=Director.new(plan,0,3)
local cooldown=Cooldowns.new({fire=1})
local enemies={}
local killed=0
for tick=0,120 do
	local now=tick*0.5
	for _,spawn in d.take(now,2) do
		enemies[spawn.id]=V.new(spawn.health,0)
	end
	local candidates={}
	for id,h in enemies do
		table.insert(candidates,{id=id,x=0,z=0,progress=id,health=h.snapshot().health})
	end
	local id=Target.select({x=0,z=0},10,"first",candidates)
	if id and cooldown.tryUse("fire",now) then
		local _,_,dead=enemies[id].damage(100,0)
		if dead then assert(d.resolve(id,"killed"));enemies[id]=nil;killed+=1 end
	end
	if d.snapshot(now).phase=="finished" then break end
end
assert(killed==#plan and d.snapshot(60).phase=="finished")
print("DefenseComposition OK")
