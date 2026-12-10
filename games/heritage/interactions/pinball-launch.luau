-- Original source launch location and 2s cooldown; max 12 server-owned balls.
local Debris=game:GetService("Debris")
local pad=script.Parent;local source=workspace:FindFirstChild("BallSource")
local template=workspace:FindFirstChild("Ball")
local folder=workspace:WaitForChild("ForgePinballs",15)
if not pad:IsA("BasePart") or not source or not source:IsA("BasePart") or not folder then return end
local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Launch ball";prompt.MaxActivationDistance=12;prompt.Parent=pad
local nextLaunch=0
prompt.Triggered:Connect(function(p)
	local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
	if not r or not h or h.Health<=0 or (r.Position-pad.Position).Magnitude>14 or os.clock()<nextLaunch or #folder:GetChildren()>=12 then return end
	nextLaunch=os.clock()+2
	local ball=Instance.new("Part");ball.Name="ForgeBall";ball.Shape=Enum.PartType.Ball
	local diameter=if template and template:IsA("BasePart") then math.clamp(template.Size.X,1,12) else 4
	ball.Size=Vector3.one*diameter;ball.Material=Enum.Material.Metal;ball.Color=Color3.fromRGB(212,222,235)
	ball.Position=source.Position-Vector3.new(0,9,0);ball.Anchored=false;ball.Parent=folder;ball:SetNetworkOwner(nil)
	ball.AssemblyLinearVelocity=Vector3.new(0,18,-45)
	Debris:AddItem(ball,45)
end)
