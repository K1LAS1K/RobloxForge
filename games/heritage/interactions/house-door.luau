-- Original public house-door interaction: visual opening, no external friend/group checks.
-- Private house ownership modes are NOT restored.
local m=script.Parent
local a,b=m:FindFirstChild("Door1"),m:FindFirstChild("Door2")
local base=m:FindFirstChild("UnderDoors")
if not a or not b or not base or not a:IsA("BasePart") or not b:IsA("BasePart") or not base:IsA("BasePart") then return end
local Players=game:GetService("Players")
local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Open public door";prompt.MaxActivationDistance=10;prompt.Parent=base
local doors={a,b};local original={}
for _,d in doors do original[d]={collide=d.CanCollide,transparency=d.Transparency} end
local opened=false;local busy=false
local function occupied()
	for _,p in Players:GetPlayers() do
		local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart")
		if r then
			for _,d in doors do
				local q=d.CFrame:PointToObjectSpace(r.Position);local half=d.Size/2+Vector3.new(3,5,3)
				if math.abs(q.X)<=half.X and math.abs(q.Y)<=half.Y and math.abs(q.Z)<=half.Z then return true end
			end
		end
	end
	return false
end
prompt.Triggered:Connect(function(p)
	local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
	if busy or not r or not h or h.Health<=0 or (r.Position-base.Position).Magnitude>12 then return end
	busy=true
	if not opened then for _,d in doors do d.CanCollide=false;d.Transparency=0.8 end;opened=true end
	task.wait(3)
	for _=1,12 do if not occupied() then break end;task.wait(0.5) end
	if not occupied() then
		for _,d in doors do d.CanCollide=original[d].collide;d.Transparency=original[d].transparency end
		opened=false
	end
	-- If still occupied, remain open rather than trap a player. Next use retries.
	busy=false
end)
