-- Original RobloxForge shared server-only game utilities.
local Players = game:GetService("Players")
local rng = Random.new()
local function alive(p)
	local c = p.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	if h and r and r:IsA("BasePart") and h.Health > 0 then return h,r end
	return nil,nil
end
local function score(p,name)
	local f=p:FindFirstChild("leaderstats")
	if not f then f=Instance.new("Folder"); f.Name="leaderstats"; f.Parent=p end
	local v=f:FindFirstChild(name)
	if not v then v=Instance.new("IntValue"); v.Name=name; v.Parent=f end
	return v
end
local function hud(p,message)
	local pg=p:FindFirstChildOfClass("PlayerGui")
	if not pg then return end
	local g=pg:FindFirstChild("ForgeGameHUD")
	if not g then
		g=Instance.new("ScreenGui"); g.Name="ForgeGameHUD"; g.ResetOnSpawn=false
		local label=Instance.new("TextLabel"); label.Name="Status"
		label.Size=UDim2.new(0.9,0,0,54); label.Position=UDim2.new(0.05,0,0,10)
		label.BackgroundColor3=Color3.fromRGB(26,33,44); label.BackgroundTransparency=0.15
		label.TextColor3=Color3.fromRGB(255,255,255); label.Font=Enum.Font.GothamBold
		label.TextWrapped=true; label.TextScaled=true; label.Parent=g; g.Parent=pg
	end
	g.Status.Text=message
end
local function part(name, size, pos, color, shape)
	local p=Instance.new("Part"); p.Name=name; p.Size=size; p.Position=pos; p.Color=color
	p.Anchored=true; p.CanCollide=false; p.CanTouch=false; p.CanQuery=false
	if shape then p.Shape=shape end
	p.Parent=workspace
	return p
end
local function survivalTick(last)
	local now=os.clock()
	if now-last < 1 then return last end
	for _,p in Players:GetPlayers() do
		local h=alive(p)
		if h then local v=score(p,"Survival"); v.Value+=1 end
	end
	return now
end
