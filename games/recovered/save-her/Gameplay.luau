-- Original local dialogue and patience example, not original character or audio.
local Players=game:GetService("Players")
local lines={"Welcome to the quiet room.","You can explore at your own pace.","Sometimes company is enough.","Thanks for spending a little time here."}
local states={}
local stand=Instance.new("Part");stand.Name="Conversation";stand.Size=Vector3.new(3,4,3);stand.Position=Vector3.new(0,2,11);stand.Anchored=true;stand.Color=Color3.fromRGB(100,150,200);stand.Parent=workspace
local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Talk";prompt.ObjectText="Companion";prompt.MaxActivationDistance=10;prompt.HoldDuration=0.3;prompt.Parent=stand
local function message(p,text)
	local pg=p:FindFirstChildOfClass("PlayerGui")
	if not pg then return end
	local gui=pg:FindFirstChild("Dialogue")
	if not gui then
		gui=Instance.new("ScreenGui");gui.Name="Dialogue";gui.ResetOnSpawn=false
		local l=Instance.new("TextLabel");l.Name="Line";l.Size=UDim2.new(0.8,0,0,64);l.Position=UDim2.new(0.1,0,0.8,0);l.TextScaled=true;l.TextWrapped=true;l.TextColor3=Color3.new(1,1,1);l.BackgroundColor3=Color3.fromRGB(25,30,45);l.Parent=gui;gui.Parent=pg
	end
	gui.Line.Text=text
end
local function setup(p)
	states[p]={index=0,last=0,joined=os.clock()}
	local f=Instance.new("Folder");f.Name="leaderstats";f.Parent=p
	local v=Instance.new("IntValue");v.Name="Time";v.Parent=f
end
Players.PlayerAdded:Connect(setup)
for _,p in Players:GetPlayers() do setup(p) end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
prompt.Triggered:Connect(function(p)
	local s=states[p];local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart")
	local h=c and c:FindFirstChildOfClass("Humanoid")
	if not s or not r or not h or h.Health<=0 or (r.Position-stand.Position).Magnitude>12 or os.clock()-s.last<2 then return end
	s.last=os.clock();s.index=s.index%#lines+1;message(p,lines[s.index])
end)
while task.wait(1) do
	for p,s in states do p.leaderstats.Time.Value=math.floor(os.clock()-s.joined) end
end
