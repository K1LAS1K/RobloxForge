-- Uses the reviewed source flipper/launcher position, not the old unrestricted BodyForce.
local pad=script.Parent;local target=workspace:FindFirstChild(TARGET)
local folder=workspace:WaitForChild("ForgePinballs",15)
if not pad:IsA("BasePart") or not target or not target:IsA("BasePart") or not folder then return end
local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Activate "..TARGET;prompt.MaxActivationDistance=12;prompt.Parent=pad
local nextUse=0
prompt.Triggered:Connect(function(p)
	local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
	if not r or not h or h.Health<=0 or (r.Position-pad.Position).Magnitude>14 or os.clock()<nextUse then return end
	nextUse=os.clock()+0.8
	for _,ball in folder:GetChildren() do
		if ball:IsA("BasePart") and ball.Name=="ForgeBall" and not ball.Anchored and ball:GetNetworkOwner()==nil and (ball.Position-target.Position).Magnitude<target.Size.Magnitude/2+12 then
			ball.AssemblyLinearVelocity=Vector3.new(ball.AssemblyLinearVelocity.X*0.5,60,-100)
		end
	end
end)
