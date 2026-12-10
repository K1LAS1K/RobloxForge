-- Server-owned shared 30s recharge, actual player/proximity validation.
local Players=game:GetService("Players")
local pad=script.Parent:FindFirstChild("Pad")
if not pad or not pad:IsA("BasePart") then return end
local nextUse=0
pad.CanTouch=true
pad.Color=Color3.fromRGB(70,190,90)
pad.Touched:Connect(function(hit)
	local c=hit:FindFirstAncestorOfClass("Model")
	local p=c and Players:GetPlayerFromCharacter(c)
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local r=c and c:FindFirstChild("HumanoidRootPart")
	if not p or p.Character~=c or not h or not r or h.Health<=0 or h.Health>=h.MaxHealth or os.clock()<nextUse then return end
	local d=pad.CFrame:PointToObjectSpace(r.Position);local half=pad.Size/2+Vector3.new(4,6,4)
	if math.abs(d.X)>half.X or math.abs(d.Y)>half.Y or math.abs(d.Z)>half.Z then return end
	nextUse=os.clock()+30;h.Health=h.MaxHealth;pad.Color=Color3.fromRGB(180,45,45)
	task.delay(30,function() if pad:IsDescendantOf(workspace) then pad.Color=Color3.fromRGB(70,190,90) end end)
end)
