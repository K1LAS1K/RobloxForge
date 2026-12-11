--!strict
local Players=game:GetService("Players")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local request=ReplicatedStorage:WaitForChild("TradeRequest") :: RemoteEvent
local state=ReplicatedStorage:WaitForChild("TradeState") :: RemoteEvent
local gui=Instance.new("ScreenGui")
gui.Name="ForgeTradeHUD"; gui.ResetOnSpawn=false
gui.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local panel=Instance.new("ScrollingFrame")
panel.Size=UDim2.new(1,-24,1,-24); panel.Position=UDim2.fromOffset(12,12)
panel.BackgroundColor3=Color3.fromRGB(24,32,44)
panel.ScrollBarThickness=6; panel.AutomaticCanvasSize=Enum.AutomaticSize.Y
panel.CanvasSize=UDim2.fromOffset(0,0); panel.Parent=gui
local constraint=Instance.new("UISizeConstraint")
constraint.MaxSize=Vector2.new(400,600); constraint.Parent=panel
local padding=Instance.new("UIPadding")
padding.PaddingTop=UDim.new(0,8); padding.PaddingBottom=UDim.new(0,8)
padding.PaddingLeft=UDim.new(0,8); padding.PaddingRight=UDim.new(0,8); padding.Parent=panel
local layout=Instance.new("UIListLayout")
layout.Padding=UDim.new(0,6); layout.SortOrder=Enum.SortOrder.LayoutOrder; layout.Parent=panel
local order=0
local function widget(class,text,height)
	local item=Instance.new(class)
	order+=1; item.LayoutOrder=order
	item.Size=UDim2.new(1,-6,0,height); item.Text=text
	item.TextColor3=Color3.fromRGB(240,246,255); item.BackgroundColor3=Color3.fromRGB(47,61,80)
	item.Font=Enum.Font.Gotham; item.TextSize=16; item.TextWrapped=true
	item.Parent=panel
	return item
end
local title=widget("TextLabel","TRADE PLAZA | Demo resources",32)
local balance=widget("TextLabel","Loading...",30)
local peer=widget("TextButton","Find nearby player",34)
local invite=widget("TextButton","Send invitation",34)
local incoming=widget("TextLabel","No invitation",30)
local join=widget("TextButton","Accept invitation",34)
local decline=widget("TextButton","Decline / withdraw",34)
local offerInfo=widget("TextLabel","No active trade",62)
local ore=widget("TextBox","0",32)
ore.PlaceholderText="Ore to offer"; ore.ClearTextOnFocus=false
local coins=widget("TextBox","0",32)
coins.PlaceholderText="Coins to offer"; coins.ClearTextOnFocus=false
local update=widget("TextButton","Set offer (ore / coins)",34)
local confirm=widget("TextButton","Confirm displayed offer",34)
local cancel=widget("TextButton","Cancel trade",34)
local status=widget("TextLabel","",48)
local current=nil
local selectedId=nil
local editingTrade=nil
local function quantities(value)
	return string.format("%d ore / %d coins",value.ore or 0,value.coins or 0)
end
local function selectedPeer()
	if not current then return nil end
	for _,p in current.peers do if p.id==selectedId then return p end end
	return nil
end
local function enable(button,enabled)
	button.Active=enabled
	button.AutoButtonColor=enabled
	button.TextTransparency=if enabled then 0 else 0.5
end
local function draftMatches(t)
	return t~=nil and tonumber(ore.Text)==(t.own.ore or 0) and tonumber(coins.Text)==(t.own.coins or 0)
end
local function draw()
	if not current then return end
	balance.Text="You own: "..quantities(current.balance)
	local target=selectedPeer()
	if selectedId~=nil and not target then selectedId=nil end
	peer.Text=if target then "Nearby: "..target.name.." (tap to cycle)" else (if #current.peers>0 then "Tap to select a nearby player" else "No nearby players")
	local p=current.invite
	incoming.Text=if p then (if p.incoming then "From: " else "Sent to: ")..p.peer..string.format(" (%ds)",p.remaining) else "No invitation"
	local t=current.trade
	local nextId=t and t.id
	if editingTrade~=nextId then
		editingTrade=nextId
		ore.Text=tostring(t and t.own.ore or 0)
		coins.Text=tostring(t and t.own.coins or 0)
	end
	offerInfo.Text=if t then string.format("With %s | Rev %d | %ds\nYou: %s%s\nThem: %s%s",t.peer,t.revision,t.remaining,quantities(t.own),if t.approved then " ✓" else "",quantities(t.other),if t.otherApproved then " ✓" else "") else "No active trade"
	status.Text=current.notice
	enable(invite,target~=nil and p==nil and t==nil)
	enable(join,p~=nil and p.incoming)
	enable(decline,p~=nil)
	enable(update,t~=nil)
	enable(confirm,draftMatches(t) and not (t and t.approved))
	enable(cancel,t~=nil)
	confirm.Text=if t and not draftMatches(t) then "Set your edited offer first" elseif t and t.approved then "Waiting for partner" else "Confirm displayed offer"
end
peer.Activated:Connect(function()
	if not current or #current.peers==0 then return end
	local index=0
	for i,p in current.peers do if p.id==selectedId then index=i; break end end
	selectedId=current.peers[index%#current.peers+1].id
	draw()
end)
invite.Activated:Connect(function()
	local target=selectedPeer()
	if target and not current.invite and not current.trade then request:FireServer("invite",target.id) end
end)
join.Activated:Connect(function()
	local p=current and current.invite
	if p and p.incoming then request:FireServer("join",p.id) end
end)
decline.Activated:Connect(function()
	local p=current and current.invite
	if p then request:FireServer(if p.incoming then "decline" else "withdraw",p.id) end
end)
update.Activated:Connect(function()
	local t=current and current.trade
	local a,b=tonumber(ore.Text),tonumber(coins.Text)
	if t and a and b and a%1==0 and b%1==0 and a>=0 and a<=100 and b>=0 and b<=1000 then request:FireServer("offer",t.id,t.revision,a,b) end
end)
confirm.Activated:Connect(function()
	local t=current and current.trade
	if t and not t.approved and draftMatches(t) then request:FireServer("confirm",t.id,t.revision) end
end)
cancel.Activated:Connect(function()
	local t=current and current.trade
	if t then request:FireServer("cancel",t.id) end
end)
ore:GetPropertyChangedSignal("Text"):Connect(draw)
coins:GetPropertyChangedSignal("Text"):Connect(draw)
state.OnClientEvent:Connect(function(nextState) current=nextState; draw() end)
request:FireServer("refresh")
