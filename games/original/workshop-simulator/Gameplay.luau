-- CraftingRules, QuestProgress and TycoonLedger are embedded above.
local Players=game:GetService("Players")
local states={}
local recipe={inputs={wood=2,ore=1},outputs={gear=1}}
local function hud(p,s,msg)
	local pg=p:FindFirstChildOfClass("PlayerGui");if not pg then return end
	local g=pg:FindFirstChild("WorkshopHUD")
	if not g then
		g=Instance.new("ScreenGui");g.Name="WorkshopHUD";g.ResetOnSpawn=false
		local l=Instance.new("TextLabel");l.Name="Status";l.Size=UDim2.new(0.92,0,0,94);l.Position=UDim2.new(0.04,0,0,8);l.BackgroundColor3=Color3.fromRGB(27,37,52);l.TextColor3=Color3.new(1,1,1);l.TextScaled=true;l.TextWrapped=true;l.Parent=g;g.Parent=pg
	end
	g.Status.Text=string.format("Wood %d | Ore %d | Gear %d | Coins %d | Factory Lv %d\nCraft quest %d/%d | %s",s.bag.wood or 0,s.bag.ore or 0,s.bag.gear or 0,s.ledger.coins,s.ledger.level,s.quest.progress,s.quest.target,msg)
end
local function setup(p)
	if states[p] then return end
	states[p]={bag={},quest=Quest.new(5),ledger=T.new(os.clock()),nextAction=0,message="Gather wood and ore, craft gear, sell, upgrade."}
end
Players.PlayerAdded:Connect(setup);for _,p in Players:GetPlayers() do setup(p) end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
local function hasRoom(bag)
	local total=0
	for _,n in bag do total+=n end
	return total<100
end
local actions={
	Wood=function(s) if (s.bag.wood or 0)<30 and hasRoom(s.bag) then s.bag.wood=(s.bag.wood or 0)+1;return "Wood +1" end;return "Wood full" end,
	Ore=function(s) if (s.bag.ore or 0)<30 and hasRoom(s.bag) then s.bag.ore=(s.bag.ore or 0)+1;return "Ore +1" end;return "Ore full" end,
	Craft=function(s)
		local bag,reason=Craft.apply(s.bag,recipe,1,100)
		if not bag then return reason end
		s.bag=bag;Quest.record(s.quest,1);return "Crafted gear"
	end,
	Sell=function(s)
		if (s.bag.gear or 0)<1 then return "No gear" end
		s.bag.gear-=1;s.ledger.coins=math.min(1000000,s.ledger.coins+8);return "Sold gear +8"
	end,
	Upgrade=function(s) return T.upgrade(s.ledger,os.clock()) and "Upgraded factory" or "Need coins or max level" end,
	Reward=function(s)
		if not Quest.claim(s.quest) then return "Craft 5 gear first / already claimed" end
		s.ledger.coins=math.min(1000000,s.ledger.coins+40);return "Quest reward +40"
	end,
}
for name,action in actions do
	local pad=workspace:WaitForChild("Stations"):WaitForChild(name)
	local prompt=Instance.new("ProximityPrompt");prompt.ActionText=name;prompt.MaxActivationDistance=12;prompt.HoldDuration=0.25;prompt.Parent=pad
	prompt.Triggered:Connect(function(p)
		local s=states[p];local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid");local now=os.clock()
		if not s or not r or not h or h.Health<=0 or (r.Position-pad.Position).Magnitude>14 or now<s.nextAction then return end
		s.nextAction=now+0.5;T.tick(s.ledger,now);s.message=action(s);hud(p,s,s.message)
	end)
end
while task.wait(0.5) do
	for p,s in states do T.tick(s.ledger,os.clock());hud(p,s,s.message) end
end
