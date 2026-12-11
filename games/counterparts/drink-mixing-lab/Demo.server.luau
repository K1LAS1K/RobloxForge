-- Independently authored RobloxForge demonstration.
local Players=game:GetService("Players")
local world=Instance.new("Folder");world.Name="ForgeDemo";world.Parent=workspace
local function part(name,size,position,color)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Position=position;p.Color=color;p.Parent=world;return p
end
local function label(p,msg)
 local g=Instance.new("BillboardGui");g.Size=UDim2.fromOffset(240,68);g.StudsOffset=Vector3.new(0,3,0);g.MaxDistance=70;g.Parent=p
 local t=Instance.new("TextLabel");t.Size=UDim2.fromScale(1,1);t.BackgroundColor3=Color3.fromRGB(20,32,48);t.TextColor3=Color3.new(1,1,1);t.TextScaled=true;t.TextWrapped=true;t.Text=msg;t.Parent=g;return t
end
local function root(player)
 local c=player.Character;local h=c and c:FindFirstChildOfClass("Humanoid");local r=c and c:FindFirstChild("HumanoidRootPart")
 if h and h.Health>0 and r then return r,h end
end
local function prompt(p,action,callback)
 local q=Instance.new("ProximityPrompt");q.ActionText=action;q.ObjectText=p.Name;q.MaxActivationDistance=9;q.RequiresLineOfSight=true;q.Parent=p
 local last=setmetatable({},{__mode="k"})
 q.Triggered:Connect(function(player)
  local r=root(player);local now=os.clock()
  if not r or (r.Position-p.Position).Magnitude>11 or now-(last[player] or -math.huge)<.5 then return end
  last[player]=now;callback(player,r)
 end)
end
local counter=part("Counter",Vector3.new(18,2,8),Vector3.new(0,1,-8),Color3.fromRGB(90,110,128))
local cup=part("Cup",Vector3.new(4,5,4),Vector3.new(0,4.5,-8),Color3.fromRGB(201,223,239));cup.Transparency=.7;cup.CanCollide=false
local liquid=part("Liquid",Vector3.new(3.5,.1,3.5),Vector3.new(0,2.1,-8),Color3.fromRGB(255,255,255));liquid.CanCollide=false
local text=label(cup,"Empty cup");local fill=0;local color=Color3.new(1,1,1);local ice={}
local function update() local height=math.max(.1,fill*4);liquid.Size=Vector3.new(3.5,height,3.5);liquid.Position=Vector3.new(0,2+height/2,-8);liquid.Color=color;liquid.Transparency=fill==0 and 1 or .12;text.Text=("Fill %d%% | Ice %d"):format(math.floor(fill*100+.5),#ice) end
local drinks={{"Berry",Color3.fromRGB(210,70,115)},{"Citrus",Color3.fromRGB(245,176,54)},{"Blue",Color3.fromRGB(55,157,226)}}
for i,d in ipairs(drinks) do
 local p=part(d[1],Vector3.new(4,2,4),Vector3.new((i-2)*6,1,-17),d[2])
 prompt(p,"Pour",function() local amount=math.min(.2,1-fill);if amount<=0 then return end;color=color:Lerp(d[2],amount/(fill+amount));fill+=amount;update() end)
end
prompt(part("Ice",Vector3.new(4,2,4),Vector3.new(11,1,-12),Color3.fromRGB(151,213,247)),"Add ice",function()
 if #ice>=4 then return end;local p=part("Ice cube",Vector3.new(.65,.65,.65),Vector3.new(-1+#ice*.7,6,-8),Color3.fromRGB(213,237,255));p.Transparency=.35;p.CanCollide=false;table.insert(ice,p);update()
end)
prompt(part("Empty",Vector3.new(4,2,4),Vector3.new(-11,1,-12),Color3.fromRGB(120,137,149)),"Reset",function() fill=0;color=Color3.new(1,1,1);for _,p in ipairs(ice) do p:Destroy() end;ice={};update() end)
update()
