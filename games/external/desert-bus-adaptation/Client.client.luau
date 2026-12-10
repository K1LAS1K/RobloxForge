-- Original RobloxForge MIT. Driver UI and keyboard/touch steering.
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
local status=RS:WaitForChild("DesertTripStatus")
local remote=RS:WaitForChild("DesertSteer")
local gui=Instance.new("ScreenGui");gui.Name="DesertHUD";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local label=Instance.new("TextLabel");label.Size=UDim2.new(.9,0,0,72);label.Position=UDim2.new(.05,0,0,12)
label.BackgroundColor3=Color3.fromRGB(20,25,34);label.TextColor3=Color3.new(1,1,1);label.TextScaled=true;label.TextWrapped=true;label.Parent=gui
local controls={}
for i,v in {-1,1} do
    local b=Instance.new("TextButton");b.Size=UDim2.fromOffset(92,64);b.AnchorPoint=Vector2.new(.5,1)
    b.Position=UDim2.new(.5,v*70,1,-22);b.Text=if v<0 then "LEFT" else "RIGHT";b.TextScaled=true;b.Parent=gui
    controls[i]=b
end
local left,right=false,false
local function setKey(key,pressed)
    if key==Enum.KeyCode.A or key==Enum.KeyCode.Left then left=pressed end
    if key==Enum.KeyCode.D or key==Enum.KeyCode.Right then right=pressed end
end
UIS.InputBegan:Connect(function(i,processed) if not processed then setKey(i.KeyCode,true) end end)
UIS.InputEnded:Connect(function(i) setKey(i.KeyCode,false) end)
UIS.WindowFocusReleased:Connect(function() left=false;right=false end)
local touches={}
for index,b in controls do
    b.InputBegan:Connect(function(i)
        if i.UserInputType==Enum.UserInputType.Touch or i.UserInputType==Enum.UserInputType.MouseButton1 then touches[i]=index end
    end)
end
UIS.InputEnded:Connect(function(i) touches[i]=nil end)
while gui.Parent do
    local isDriver=status:GetAttribute("Driver")==player.UserId
    local active=isDriver and status:GetAttribute("Phase")=="driving"
    label.Text=string.format("%s\n%d / %d m | offset %.1f",status:GetAttribute("Message") or "",status:GetAttribute("Distance") or 0,status:GetAttribute("Target") or 1200,status:GetAttribute("Offset") or 0)
    for _,b in controls do b.Visible=active end
    if active then
        local l,r=left,right
        for _,i in touches do if i==1 then l=true else r=true end end
        remote:FireServer((r and 1 or 0)-(l and 1 or 0))
    else table.clear(touches);left=false;right=false end
    task.wait(.12)
end
