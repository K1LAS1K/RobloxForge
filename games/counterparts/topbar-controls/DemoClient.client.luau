local Players=game:GetService("Players")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="ForgeDemo";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local function box(parent,name,size,pos,text)
 local t=Instance.new("TextButton");t.Name=name;t.Size=size;t.Position=pos;t.Text=text;t.TextScaled=true;t.TextWrapped=true;t.BackgroundColor3=Color3.fromRGB(41,65,91);t.TextColor3=Color3.new(1,1,1);t.Parent=parent
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=t;return t
end

local TweenService=game:GetService("TweenService")
local bar=Instance.new("Frame");bar.Size=UDim2.new(.9,0,0,44);bar.Position=UDim2.new(.05,0,0,60);bar.BackgroundTransparency=1;bar.Parent=gui
local panel=Instance.new("TextLabel");panel.Size=UDim2.fromOffset(260,120);panel.Position=UDim2.fromOffset(20,114);panel.TextScaled=true;panel.TextWrapped=true;panel.BackgroundColor3=Color3.fromRGB(23,39,57);panel.TextColor3=Color3.new(1,1,1);panel.Visible=false;panel.Parent=gui
local selected=nil;local counter=Instance.new("NumberValue");counter.Parent=gui;local tween
local count=box(bar,"Count",UDim2.fromScale(.24,1),UDim2.fromScale(.75,0),"0")
counter.Changed:Connect(function(value) count.Text=tostring(math.floor(value)) end)
count.Activated:Connect(function() if tween then tween:Cancel() end;tween=TweenService:Create(counter,TweenInfo.new(.35),{Value=math.min(9999,counter.Value+10)});tween:Play() end)
for i,name in ipairs({"Info","Inventory","Options"}) do
 local b=box(bar,name,UDim2.fromScale(.24,1),UDim2.fromScale((i-1)*.25,0),name)
 b.Activated:Connect(function() if selected==name then selected=nil;panel.Visible=false else selected=name;panel.Text=name.." panel (local preview)";panel.Visible=true end end)
end
local health=Instance.new("TextLabel");health.Size=UDim2.fromOffset(160,30);health.Position=UDim2.fromOffset(20,245);health.Parent=gui
local connection
local function attach(c)
 if connection then connection:Disconnect();connection=nil end
 local h=c:WaitForChild("Humanoid",10);if not h or player.Character~=c then return end
 local function update() health.Text=("Health %.0f / %.0f"):format(h.Health,h.MaxHealth) end
 connection=h.HealthChanged:Connect(update);update()
end
player.CharacterAdded:Connect(attach);if player.Character then task.spawn(attach,player.Character) end
