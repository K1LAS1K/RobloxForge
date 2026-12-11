local Players=game:GetService("Players")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="ForgeDemo";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local function box(parent,name,size,pos,text)
 local t=Instance.new("TextButton");t.Name=name;t.Size=size;t.Position=pos;t.Text=text;t.TextScaled=true;t.TextWrapped=true;t.BackgroundColor3=Color3.fromRGB(41,65,91);t.TextColor3=Color3.new(1,1,1);t.Parent=parent
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=t;return t
end

local remote=game:GetService("ReplicatedStorage"):WaitForChild("ForgeCardLab",15);if not remote then return end
local rev=0;local selected=1;local buttons={}
local status=box(gui,"Status",UDim2.fromOffset(320,45),UDim2.fromOffset(12,100),"Approach table and press View")
for i=1,8 do local b=box(gui,"Card"..i,UDim2.fromScale(.105,.12),UDim2.fromScale(.055+(i-1)*.112,.57),"-");buttons[i]=b;b.Activated:Connect(function() selected=i;for j,c in ipairs(buttons) do c.BackgroundColor3=j==i and Color3.fromRGB(69,143,142) or Color3.fromRGB(41,65,91) end end) end
for i,a in ipairs({"View","Draw","Discard","Meld","Reset"}) do local b=box(gui,a,UDim2.fromScale(.17,.07),UDim2.fromScale(.055+(i-1)*.18,.73),a);b.Activated:Connect(function() remote:FireServer(a,rev,selected) end) end
local suits={"S","H","D","C"}
remote.OnClientEvent:Connect(function(hand,drawn,score,left,r)
 rev=r;for i,b in ipairs(buttons) do local c=hand[i];b.Text=c and (suits[c.suit].." "..c.rank) or "-";b.Visible=c~=nil end
 status.Text=("Score %d | Deck %d | %s"):format(score,left,drawn and "Discard or meld" or "Draw")
end)
