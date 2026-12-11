--!strict
-- Original private farms; no durable inventory or offline growth.
local Players=game:GetService("Players")
local Farm=require(script.Parent.FarmSession)
local Plot=require(script.Parent.FarmPlot)
local Crop=require(script.Parent.CropPlot)
local Ledger=require(script.Parent.ResourceLedger)
local Shop=require(script.Parent.ShopCatalog)
local Objectives=require(script.Parent.ObjectiveSet)
local Reward=require(script.Parent.QuestReward)
local QuestChain=require(script.Parent.QuestChain)
local MAX=8
local DEFINITIONS={
	wheat={duration=8,yield=3,seed="wheatSeed",product="wheat",water="water",boost=3},
	berry={duration=14,yield=4,seed="berrySeed",product="berry",water="water",boost=5},
}
local QUESTS={
	{id="First harvest",targets={harvest=2},rewards={coins=12}},
	{id="Careful grower",targets={water=2,harvest=3},rewards={coins=20}},
	{id="Market farmer",targets={sell=12},rewards={coins=30}},
}
local shop=Shop.new({
	wheatSeed={currency="coins",item="wheatSeed",buy=3,sell=0},
	berrySeed={currency="coins",item="berrySeed",buy=5,sell=0},
	wheat={currency="coins",item="wheat",buy=4,sell=2},
	berry={currency="coins",item="berry",buy=6,sell=3},
})
local world=Instance.new("Folder")
world.Name="HarvestValley";world.Parent=workspace
local farms={}
local sessions={}
local function part(name,pos,size,color,parent)
	local p=Instance.new("Part")
	p.Name=name;p.Position=pos;p.Size=size;p.Anchored=true;p.Color=color
	p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Parent=parent
	return p
end
local function label(part,text)
	local gui=Instance.new("BillboardGui")
	gui.Size=UDim2.fromOffset(150,38);gui.StudsOffset=Vector3.new(0,3,0)
	gui.AlwaysOnTop=true;gui.MaxDistance=60;gui.Parent=part
	local t=Instance.new("TextLabel")
	t.Size=UDim2.fromScale(1,1);t.TextScaled=true;t.BackgroundTransparency=0.25
	t.BackgroundColor3=Color3.fromRGB(28,39,30);t.TextColor3=Color3.new(1,1,1)
	t.Text=text;t.Parent=gui
	return t
end
local function prompt(parent,action)
	local p=Instance.new("ProximityPrompt")
	p.ActionText=action;p.MaxActivationDistance=10;p.HoldDuration=0.2;p.Parent=parent
	return p
end
local function allowed(player,entry,location,now)
	if not entry or sessions[player]~=entry or entry.area.owner~=player or player.Parent~=Players then return false end
	local c=player.Character
	local h=c and c:FindFirstChildOfClass("Humanoid")
	local r=c and c:FindFirstChild("HumanoidRootPart")
	if not h or h.Health<=0 or not r or not r:IsA("BasePart") or not c:IsDescendantOf(workspace)
		or (r.Position-location.Position).Magnitude>12 or now-entry.last<0.35 then return false end
	entry.last=now
	return true
end
local function refresh(player,entry,now)
	local s=entry.farm.snapshot(now)
	if not s then return end
	for id,value in s.balances do player:SetAttribute("Farm_"..id,value) end
	local quest=entry.quest.snapshot()
	local description="All farm quests complete"
	if quest.phase~="finished" then
		local lines={}
		for event,target in quest.targets do
			table.insert(lines,event.." "..quest.progress[event].."/"..target)
		end
		table.sort(lines)
		description=quest.index.."/"..quest.total.." "..quest.id.." | "..table.concat(lines," | ")
		if quest.phase=="ready" then description..=" | Claim +"..quest.rewards.coins.." at quest board" end
	end
	player:SetAttribute("FarmQuest",description)
	for i,snap in s.plots do
		local bed=entry.area.beds[i]
		local ready=snap.phase=="ready"
		local empty=snap.phase=="empty"
		bed.action.Enabled=empty or ready or snap.canWater
		bed.action.ActionText=if empty then "Plant "..bed.kind elseif ready then "Harvest" elseif snap.canWater then "Water (1)" else "Growing"
		bed.action.ObjectText="Plot "..i
		bed.text.Text=if empty then bed.kind.." | empty" elseif ready then bed.kind.." | ready" else bed.kind.." | "..math.ceil(snap.remaining).."s"..(if snap.watered then " | watered" else "")
		bed.visual.Transparency=if empty then 1 else 0
		local duration=DEFINITIONS[bed.kind].duration
		local ratio=if empty then 0 else math.clamp(1-snap.remaining/duration,0,1)
		local height=0.3+2.7*ratio
		bed.visual.Size=Vector3.new(3,height,3)
		bed.visual.Position=bed.soil.Position+Vector3.new(0,bed.soil.Size.Y/2+height/2,0)
		bed.visual.Color=if ready then (if bed.kind=="wheat" then Color3.fromRGB(235,190,70) else Color3.fromRGB(180,55,125)) else Color3.fromRGB(75,170,95)
	end
end
for id=1,MAX do
	local x=-57+((id-1)%4)*38
	local z=if id<=4 then -36 else 36
	local ground=part("Farm"..id,Vector3.new(x,0.15,z),Vector3.new(32,0.3,32),Color3.fromRGB(92,145,74),world)
	local sign=part("Sign"..id,Vector3.new(x,2,z+(if id<=4 then 15 else -15)),Vector3.new(6,4,0.5),Color3.fromRGB(110,80,48),world)
	local area={owner=nil,beds={},sign=label(sign,"Farm "..id.." | available"),id=id}
	farms[id]=area
	for i=1,4 do
		local kind=if i<=2 then "wheat" else "berry"
		local pos=ground.Position+Vector3.new(if i%2==1 then -7 else 7,0.4,if i<=2 then -7 else 7)
		local soil=part("Soil"..id.."_"..i,pos,Vector3.new(10,0.6,10),Color3.fromRGB(100,65,42),world)
		local visual=part("Crop"..id.."_"..i,pos+Vector3.new(0,1,0),Vector3.new(3,1,3),Color3.fromRGB(75,170,95),world)
		visual.Transparency=1;visual.CanCollide=false;visual.CanTouch=false;visual.CanQuery=false
		local action=prompt(soil,"Plant "..kind);action.Enabled=false
		local bed={kind=kind,soil=soil,visual=visual,action=action,text=label(soil,kind.." | empty")}
		area.beds[i]=bed
		action.Triggered:Connect(function(player)
			local entry=sessions[player]
			local now=time()
			if area.owner~=player or not allowed(player,entry,soil,now) or entry.area~=area then return end
			local snap=entry.farm.snapshot(now).plots[i]
			local ok,reason=false,"not-ready"
			if snap.phase=="empty" then ok,reason=entry.farm.plant(i,kind,snap.revision,now)
			elseif snap.phase=="ready" then ok,reason=entry.farm.harvest(i,snap.revision,now)
			elseif snap.canWater then ok,reason=entry.farm.water(i,snap.revision,now) end
			if ok and snap.phase=="ready" then entry.quest.record("harvest",1)
			elseif ok and snap.canWater then entry.quest.record("water",1) end
			player:SetAttribute("FarmNotice",if ok then (if snap.phase=="empty" then "Planted "..kind elseif snap.phase=="ready" then "Harvested "..kind else "Watered "..kind) else reason)
			refresh(player,entry,now)
		end)
	end
end
local function admit(player)
	if sessions[player] then return end
	for _,area in farms do
		if not area.owner then
			local ledger=Ledger.new({coins=10000,wheatSeed=30,berrySeed=30,wheat=60,berry=60,water=12},{coins=12,wheatSeed=2,berrySeed=2,water=4})
			local e={area=area,farm=Farm.new(Plot,Crop,ledger,shop,DEFINITIONS,4),ledger=ledger,quest=QuestChain.new(Objectives,Reward,ledger,QUESTS),last=-math.huge,lastRefill=-math.huge}
			area.owner=player;sessions[player]=e;area.sign.Text="Farm "..area.id.." | "..player.Name
			player:SetAttribute("FarmSlot",area.id);player:SetAttribute("FarmNotice","Visit your numbered farm")
			refresh(player,e,time())
			return
		end
	end
	player:SetAttribute("FarmSlot",0);player:SetAttribute("FarmNotice","All farms occupied; waiting for a free farm")
end
Players.PlayerAdded:Connect(admit)
Players.PlayerRemoving:Connect(function(player)
	local entry=sessions[player]
	if not entry then return end
	local area=entry.area
	sessions[player]=nil;area.owner=nil;area.sign.Text="Farm "..area.id.." | available"
	for _,bed in area.beds do
		bed.visual.Transparency=1;bed.action.Enabled=false;bed.text.Text=bed.kind.." | empty"
	end
end)
local well=part("WaterWell",Vector3.new(0,1.5,-10),Vector3.new(8,3,8),Color3.fromRGB(75,155,205),world)
label(well,"Water well | free refill")
local refill=prompt(well,"Refill water (up to 12)")
refill.Triggered:Connect(function(player)
	local entry=sessions[player]
	local now=time()
	if not allowed(player,entry,well,now) then return end
	if now-entry.lastRefill<5 then player:SetAttribute("FarmNotice","Well cooldown");return end
	local amount=12-entry.ledger.snapshot().water
	if amount<=0 then player:SetAttribute("FarmNotice","Water full");return end
	if entry.ledger.apply({water=amount}) then
		entry.lastRefill=now
		player:SetAttribute("FarmNotice","Water refilled")
		refresh(player,entry,now)
	end
end)
local board=part("QuestBoard",Vector3.new(20,2,-10),Vector3.new(8,4,2),Color3.fromRGB(125,90,55),world)
label(board,"Farm quest rewards")
local claim=prompt(board,"Claim completed quest")
claim.Triggered:Connect(function(player)
	local entry=sessions[player]
	local now=time()
	if not allowed(player,entry,board,now) then return end
	local snap=entry.quest.snapshot()
	local ok,reason=entry.quest.claim(snap.index)
	player:SetAttribute("FarmNotice",if ok then "Quest reward received" else reason)
	refresh(player,entry,now)
end)
local offers={
	{id="wheatSeed",side="buy",text="Buy wheat seed (3)",quantity=1},
	{id="berrySeed",side="buy",text="Buy berry seed (5)",quantity=1},
	{id="wheat",side="sell",text="Sell wheat (2 each)",quantity=3},
	{id="berry",side="sell",text="Sell berries (3 each)",quantity=4},
}
for i,offer in offers do
	local stall=part("Market"..i,Vector3.new(-21+(i-1)*14,1.5,10),Vector3.new(8,3,6),Color3.fromRGB(160,118,68),world)
	label(stall,offer.text)
	local p=prompt(stall,offer.text)
	p.Triggered:Connect(function(player)
		local entry=sessions[player]
		local now=time()
		if not allowed(player,entry,stall,now) then return end
		local quantity=offer.quantity
		if offer.side=="sell" then quantity=math.min(quantity,entry.farm.snapshot(now).balances[offer.id]) end
		if quantity<1 then player:SetAttribute("FarmNotice","No produce to sell");return end
		local ok,reason=entry.farm.exchange(offer.id,offer.side,quantity)
		if ok and offer.side=="sell" then entry.quest.record("sell",quantity) end
		player:SetAttribute("FarmNotice",if ok then offer.side.." "..quantity.." "..offer.id else reason)
		refresh(player,entry,now)
	end)
end
for _,player in Players:GetPlayers() do admit(player) end
task.spawn(function()
	while true do
		local now=time()
		for player,entry in sessions do refresh(player,entry,now) end
		for _,player in Players:GetPlayers() do
			if not sessions[player] then
				for _,area in farms do if not area.owner then admit(player);break end end
			end
		end
		task.wait(0.5)
	end
end)
