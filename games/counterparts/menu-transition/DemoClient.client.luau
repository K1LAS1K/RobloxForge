local Players=game:GetService("Players")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="ForgeDemo";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local function box(parent,name,size,pos,text)
 local t=Instance.new("TextButton");t.Name=name;t.Size=size;t.Position=pos;t.Text=text;t.TextScaled=true;t.TextWrapped=true;t.BackgroundColor3=Color3.fromRGB(41,65,91);t.TextColor3=Color3.new(1,1,1);t.Parent=parent
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=t;return t
end

local TweenService=game:GetService("TweenService")
local panel=Instance.new("Frame");panel.Size=UDim2.fromScale(.54,.58);panel.AnchorPoint=Vector2.new(.5,.5);panel.Position=UDim2.fromScale(.5,.5);panel.BackgroundColor3=Color3.fromRGB(20,30,47);panel.Parent=gui
local title=Instance.new("TextLabel");title.Size=UDim2.fromScale(1,.2);title.BackgroundTransparency=1;title.TextColor3=Color3.new(1,1,1);title.TextScaled=true;title.Text="FORGE DEMO";title.Parent=panel
local busy=false;local page="Main";local buttons={}
local function show(name)
 page=name;title.Text=name=="Main" and "FORGE DEMO" or name
 for k,b in pairs(buttons) do b.Visible=(name=="Main" and k~="Back") or (name~="Main" and k=="Back") end
end
local function go(name)
 if busy then return end;busy=true
 local a=TweenService:Create(panel,TweenInfo.new(.2),{Position=UDim2.fromScale(-.4,.5)});a:Play();a.Completed:Wait()
 show(name);panel.Position=UDim2.fromScale(1.4,.5)
 local b=TweenService:Create(panel,TweenInfo.new(.25),{Position=UDim2.fromScale(.5,.5)});b:Play();b.Completed:Wait();busy=false
end
for i,name in ipairs({"Start","Preview","Info","Credits","Back"}) do
 local b=box(panel,name,UDim2.fromScale(.7,.14),UDim2.fromScale(.15,i==5 and .75 or .2+(i-1)*.17),name);buttons[name]=b
 b.Activated:Connect(function() if name=="Back" then go("Main") elseif name=="Start" then if not busy then panel.Visible=false end else go(name) end end)
end
local reopen=box(gui,"Reopen",UDim2.fromOffset(110,40),UDim2.fromOffset(20,80),"Menu")
reopen.Activated:Connect(function() if not busy then show("Main");panel.Visible=true end end);show("Main")
