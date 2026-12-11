local Players=game:GetService("Players")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="ForgeDemo";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local function box(parent,name,size,pos,text)
 local t=Instance.new("TextButton");t.Name=name;t.Size=size;t.Position=pos;t.Text=text;t.TextScaled=true;t.TextWrapped=true;t.BackgroundColor3=Color3.fromRGB(41,65,91);t.TextColor3=Color3.new(1,1,1);t.Parent=parent
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,8);corner.Parent=t;return t
end

local TweenService=game:GetService("TweenService")
local CAS=game:GetService("ContextActionService")
local b=box(gui,"Demo",UDim2.fromOffset(160,64),UDim2.fromScale(.4,.35),"Activate [X]")
local count=0;local rng=Random.new();local tween
local function activate()
 count+=1;b.Text=("Activated %d"):format(count);b.BackgroundColor3=Color3.fromHSV(rng:NextNumber(),.65,.7)
 if tween then tween:Cancel() end
 tween=TweenService:Create(b,TweenInfo.new(.25,Enum.EasingStyle.Quad),{Position=UDim2.fromScale(rng:NextNumber(.12,.55),rng:NextNumber(.25,.65))});tween:Play()
end
b.Activated:Connect(activate)
CAS:BindAction("ForgeActivate",function(_,state) if state==Enum.UserInputState.Begin then activate() end;return Enum.ContextActionResult.Sink end,false,Enum.KeyCode.X,Enum.KeyCode.ButtonX)
gui.Destroying:Connect(function() CAS:UnbindAction("ForgeActivate");if tween then tween:Cancel() end end)
