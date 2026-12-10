-- Original procedural prop animation demonstration; no original Ruddev clips or Roblox animation IDs.
local TweenService=game:GetService("TweenService")
local prop=Instance.new("Part");prop.Name="AnimatedProp";prop.Anchored=true;prop.Size=Vector3.new(3,3,3);prop.Material=Enum.Material.Neon;prop.Color=Color3.fromRGB(85,180,235);prop.CFrame=CFrame.new(0,3,10);prop.Parent=workspace
local base=prop.CFrame
local busy=false
local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Play original prop clip";prompt.MaxActivationDistance=12;prompt.Parent=prop
prompt.Triggered:Connect(function(p)
	local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
	if busy or not r or not h or h.Health<=0 or (r.Position-prop.Position).Magnitude>14 then return end
	busy=true
	for _,target in ipairs({base*CFrame.new(0,4,0)*CFrame.Angles(0,math.pi/2,0),base*CFrame.Angles(0,math.pi,0),base}) do
		if not prop.Parent then break end
		local t=TweenService:Create(prop,TweenInfo.new(0.6,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut),{CFrame=target})
		t:Play();t.Completed:Wait()
	end
	busy=false
end)
