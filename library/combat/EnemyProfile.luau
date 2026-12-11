--!strict
-- Fixed original defense archetypes. No client-provided modifiers.
local E={}
local rules={
	normal={speed=8,resistance=0,baseDamage=1,reward=6},
	fast={speed=13,resistance=0,baseDamage=1,reward=6},
	armored={speed=6,resistance=0.35,baseDamage=2,reward=9},
	boss={speed=5,resistance=0.15,baseDamage=4,reward=20},
}
function E.get(kind:string)
	if type(kind)~="string" then return nil end
	local profile=rules[kind]
	if not profile then return nil end
	return table.clone(profile)
end
return E
