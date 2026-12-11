--!strict
-- Original multiplayer demo. No persistent or real-money currency.
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local Ledger=require(script.Parent.TradeLedger)
local Session=require(script.Parent.TradeSession)
local Coordinator=require(script.Parent.TradeCoordinator)
local Invites=require(script.Parent.TradeInvites)
local Budget=require(script.Parent.RemoteBudget)
local Protocol=require(script.Parent.TradeProtocol)
local request=ReplicatedStorage:WaitForChild("TradeRequest") :: RemoteEvent
local state=ReplicatedStorage:WaitForChild("TradeState") :: RemoteEvent
local MAX=32
local ledger=Ledger.new({ore=100,coins=1000},MAX)
local coordinator=Coordinator.new(ledger,Session,16,90)
local invites=Invites.new(ledger,coordinator,16,20)
local budget=Budget.new(2,5,MAX,{"trade"})
local ids={}
local owners={}
local notices={}
local serial=0
local function live(player)
	local character=player and player.Character
	local root=character and character:FindFirstChild("HumanoidRootPart")
	local humanoid=character and character:FindFirstChildOfClass("Humanoid")
	if player and player.Parent==Players and root and root:IsA("BasePart") and humanoid and humanoid.Health>0 and character:IsDescendantOf(workspace) then return root end
	return nil
end
local function nearby(a,b)
	local ra,rb=live(owners[a]),live(owners[b])
	return ra~=nil and rb~=nil and (ra.Position-rb.Position).Magnitude<=24
end
local function peerOf(snap,id)
	for other in snap.offers do if other~=id then return other end end
	return nil
end
local function message(id,value)
	if owners[id] then notices[id]=value end
end
local function add(player)
	if ids[player] then return end
	serial+=1
	if not ledger.open(serial,{ore=if serial%2==1 then 20 else 5,coins=if serial%2==1 then 20 else 100}) then
		return
	end
	ids[player]=serial; owners[serial]=player
	message(serial,"Select a nearby player to trade.")
end
Players.PlayerAdded:Connect(add)
Players.PlayerRemoving:Connect(function(player)
	local id=ids[player]
	if not id then return end
	invites.disconnect(id,time())
	ledger.remove(id); Budget.remove(budget,id)
	ids[player]=nil; owners[id]=nil; notices[id]=nil
end)
for _,player in Players:GetPlayers() do add(player) end
local function publish(player,id,now)
	local balance=ledger.snapshot(id)
	if not balance then return end
	local peers={}
	for other,p in owners do
		if other~=id and nearby(id,other) then table.insert(peers,{id=other,name=p.Name}) end
	end
	table.sort(peers,function(a,b) return a.id<b.id end)
	local invitation=invites.snapshot(id,now)
	local tradeId=coordinator.activeSession(id,now)
	local snap=tradeId and coordinator.snapshot(id,tradeId,now)
	local trade=nil
	if snap then
		local peer=peerOf(snap,id)
		if peer then
			-- Never send sparse numeric-keyed maps or global membership to clients.
			trade={id=tradeId,revision=snap.revision,remaining=math.max(0,math.ceil(snap.deadline-now)),peer=owners[peer] and owners[peer].Name or "Player",
				own=snap.offers[id],other=snap.offers[peer],approved=snap.approved[id]==true,
				otherApproved=snap.approved[peer]==true}
		end
	end
	local invite=nil
	if invitation then
		local peer=if invitation.sender==id then invitation.recipient else invitation.sender
		invite={id=invitation.id,remaining=math.max(0,math.ceil(invitation.deadline-now)),incoming=invitation.recipient==id,peer=owners[peer] and owners[peer].Name or "Player"}
	end
	state:FireClient(player,{balance=balance,peers=peers,invite=invite,trade=trade,notice=notices[id] or ""})
end
local function action(player,...)
	local id=ids[player]
	if not id or player.Parent~=Players then return end
	local now=time()
	if not Budget.allow(budget,id,"trade",now) then return end
	local decoded=Protocol.parse(...)
	if not decoded then return end
	local kind,token,revision,ore,coins=decoded.kind,decoded.token,decoded.revision,decoded.ore,decoded.coins
	if kind=="refresh" then publish(player,id,now); return end
	if token==nil then return end
	if kind=="invite" then
		if not nearby(id,token) then message(id,"Move closer to a living player."); return end
		local result,reason=invites.send(id,token,now)
		message(id,if result then "Invitation sent." else reason)
	elseif kind=="join" or kind=="decline" or kind=="withdraw" then
		local pending=invites.snapshot(id,now)
		if not pending or pending.id~=token then return end
		if kind=="join" then
			if not nearby(pending.sender,pending.recipient) then message(id,"Too far away."); return end
			local result,reason=invites.accept(id,token,now)
			message(id,if result then "Trade opened." else reason)
			if result then message(pending.sender,"Trade opened.") end
		elseif kind=="decline" then
			if invites.decline(id,token,now) then message(pending.sender,"Invitation declined."); message(id,"Declined.") end
		elseif invites.withdraw(id,token,now) then message(pending.recipient,"Invitation withdrawn."); message(id,"Withdrawn.") end
	elseif kind=="offer" or kind=="confirm" or kind=="cancel" then
		local snap=coordinator.snapshot(id,token,now)
		if not snap then return end
		local peer=peerOf(snap,id)
		if not peer then return end
		if kind=="cancel" or not nearby(id,peer) then
			coordinator.cancel(id,token,now)
			message(id,"Trade cancelled."); message(peer,"Trade cancelled.")
			return
		end
		if revision==nil then return end
		if kind=="offer" then
			if ore==nil or coins==nil then return end
			local offer={}
			if ore>0 then offer.ore=ore end
			if coins>0 then offer.coins=coins end
			local ok,reason=coordinator.setOffer(id,token,revision,offer,now)
			message(id,if ok then "Offer updated. Confirm the new revision." else reason)
		else
			local ok,reason=coordinator.accept(id,token,revision,now)
			message(id,if ok and reason=="ok" then "Trade completed!" else reason)
			if ok and reason=="ok" then message(peer,"Trade completed!")
			elseif not ok and coordinator.activeSession(id,now)==nil then message(peer,"Trade failed: "..reason) end
		end
	end
end
request.OnServerEvent:Connect(action)
-- Bounded 32-player refresh; no per-request broadcast or untrusted text.
task.spawn(function()
	while true do
		local now=time()
		invites.count(now)
		for id,player in owners do
			local pending=invites.snapshot(id,now)
			if pending and not nearby(pending.sender,pending.recipient) then
				if invites.withdraw(pending.sender,pending.id,now) then
					message(pending.sender,"Invitation cancelled: distance or respawn.")
					message(pending.recipient,"Invitation cancelled: distance or respawn.")
				end
			end
			local tradeId=coordinator.activeSession(id,now)
			local snap=tradeId and coordinator.snapshot(id,tradeId,now)
			local peer=snap and peerOf(snap,id)
			if peer and not nearby(id,peer) then
				coordinator.cancel(id,tradeId,now)
				message(id,"Trade cancelled: distance or respawn.")
				message(peer,"Trade cancelled: distance or respawn.")
			end
			publish(player,id,now)
		end
		task.wait(0.5)
	end
end)
