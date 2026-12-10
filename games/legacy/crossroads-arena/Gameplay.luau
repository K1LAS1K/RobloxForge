-- Original rotating control-point arena. Uses positions from the source map.
local points=workspace:WaitForChild("ControlPoints")
local locations=points:GetChildren()
table.sort(locations,function(a,b) return a.Name<b.Name end)
assert(#locations>=2,"missing control points")
local active=1
local nextSwitch=os.clock()+30
local lastAward=0
local message="Capture the glowing point to score. First to 20 wins."
while task.wait(0.25) do
	local now=os.clock()
	if now>=nextSwitch then active=active%#locations+1; nextSwitch=now+30 end
	for i,m in ipairs(locations) do
		m.Transparency=if i==active then 0.15 else 0.8
		m.Color=if i==active then Color3.fromRGB(0,255,160) else Color3.fromRGB(100,100,110)
	end
	if now-lastAward>=2 then
		lastAward=now
		local winner=nil
		for _,p in Players:GetPlayers() do
			local _,r=alive(p)
			local capture=score(p,"Capture")
			score(p,"Wins")
			if r and (r.Position-locations[active].Position).Magnitude<=14 then
				capture.Value+=1
				if capture.Value>=20 and not winner then winner=p end
			end
		end
		if winner then
			local wins=score(winner,"Wins"); wins.Value+=1
			for _,p in Players:GetPlayers() do score(p,"Capture").Value=0 end
			message=winner.DisplayName.." won the round! Capture the next point."
			active=active%#locations+1; nextSwitch=now+30
		end
	end
	for _,p in Players:GetPlayers() do
		hud(p,message.." | Point "..active.." | "..math.max(0,math.ceil(nextSwitch-now)).."s")
	end
end
