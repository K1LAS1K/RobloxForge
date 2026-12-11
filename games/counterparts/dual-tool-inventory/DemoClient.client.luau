local Players=game:GetService("Players")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="ForgeDemo";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local function box(parent,name,size,pos,text)
 local t=Instance.new("TextButton");t.Name=name;t.Size=size;t.Position=pos;t.Text=text;t.TextScaled=true;t.TextWrapped=true;t.BackgroundColor3=Color3.fromRGB(41,65,91);t.TextColor3=Color3.new(1,1,1);t.Parent=parent
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=t;return t
end

local CAS=game:GetService("ContextActionService")
local slots={1,2};local names={"Lantern","Compass","Flag"};local buttons={}
local function cycle(i)
 slots[i]=slots[i]%#names+1
 if slots[i]==slots[3-i] then slots[i]=slots[i]%#names+1 end
 for j,b in ipairs(buttons) do b.Text=(j==1 and "Left: " or "Right: ")..names[slots[j]] end
end
for i=1,2 do local b=box(gui,"Slot"..i,UDim2.fromOffset(160,54),UDim2.new(.5,(i-1)*170-165,.78,0),(i==1 and "Left: " or "Right: ")..names[slots[i]]);buttons[i]=b;b.Activated:Connect(function() cycle(i) end) end
CAS:BindAction("ForgeLeftSlot",function(_,s) if s==Enum.UserInputState.Begin then cycle(1) end;return Enum.ContextActionResult.Sink end,false,Enum.KeyCode.Q)
CAS:BindAction("ForgeRightSlot",function(_,s) if s==Enum.UserInputState.Begin then cycle(2) end;return Enum.ContextActionResult.Sink end,false,Enum.KeyCode.E)
gui.Destroying:Connect(function() CAS:UnbindAction("ForgeLeftSlot");CAS:UnbindAction("ForgeRightSlot") end)
