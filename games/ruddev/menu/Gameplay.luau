-- Original offline menu/preview example on the retained baseplate. No purchases, data or teleport calls.
local Players=game:GetService("Players")
local colors={Color3.fromRGB(60,160,240),Color3.fromRGB(230,100,80),Color3.fromRGB(100,210,145)}
local platform=Instance.new("Part");platform.Name="Preview";platform.Anchored=true;platform.Size=Vector3.new(8,1,8);platform.Position=Vector3.new(0,0.5,12);platform.Color=colors[1];platform.Parent=workspace
local preview=Instance.new("Part");preview.Name="LocalPreview";preview.Anchored=true;preview.CanCollide=false;preview.Size=Vector3.new(3,5,2);preview.Position=Vector3.new(0,3.5,12);preview.Color=colors[1];preview.Parent=workspace
local last={}
local function show(p,t)
	local pg=p:FindFirstChildOfClass("PlayerGui");if not pg then return end
	local g=pg:FindFirstChild("LocalMenu")
	if not g then
		g=Instance.new("ScreenGui");g.Name="LocalMenu";g.ResetOnSpawn=false
		local l=Instance.new("TextLabel");l.Name="Status";l.Size=UDim2.new(0.85,0,0,60);l.Position=UDim2.new(0.075,0,0,8);l.TextScaled=true;l.TextWrapped=true;l.BackgroundColor3=Color3.fromRGB(25,32,48);l.TextColor3=Color3.new(1,1,1);l.Parent=g;g.Parent=pg
	end
	g.Status.Text=t
end
for i,color in ipairs(colors) do
	local pad=Instance.new("Part");pad.Name="PreviewChoice"..i;pad.Anchored=true;pad.Size=Vector3.new(5,1,5);pad.Position=Vector3.new((i-2)*8,0.5,0);pad.Color=color;pad.Parent=workspace
	local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Preview color";prompt.MaxActivationDistance=10;prompt.Parent=pad
	prompt.Triggered:Connect(function(p)
		local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
		if not r or not h or h.Health<=0 or (r.Position-pad.Position).Magnitude>12 or (last[p] or 0)>os.clock() then return end
		last[p]=os.clock()+0.5;preview.Color=color;show(p,"Local preview selected. Main and Test are separate place files in this collection.")
	end)
end
local function setup(p)
	task.spawn(function() if p:WaitForChild("PlayerGui",10) then show(p,"Offline lobby | Walk to a colored pad and choose a preview. No account or purchases.") end end)
end
Players.PlayerAdded:Connect(setup);for _,p in Players:GetPlayers() do setup(p) end
Players.PlayerRemoving:Connect(function(p) last[p]=nil end)
