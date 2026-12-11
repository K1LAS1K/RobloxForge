local player=game:GetService("Players").LocalPlayer
local remote=game:GetService("ReplicatedStorage"):WaitForChild("ForgeDialogue",15);if not remote then return end
local gui=Instance.new("ScreenGui");gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local frame=Instance.new("Frame");frame.Size=UDim2.fromScale(.65,.28);frame.Position=UDim2.fromScale(.175,.65);frame.BackgroundColor3=Color3.fromRGB(22,34,52);frame.Visible=false;frame.Parent=gui
local text=Instance.new("TextLabel");text.Size=UDim2.fromScale(1,.52);text.TextWrapped=true;text.TextScaled=true;text.BackgroundTransparency=1;text.TextColor3=Color3.new(1,1,1);text.Parent=frame
local rev=0;local buttons={}
for i=1,2 do local b=Instance.new("TextButton");b.Size=UDim2.fromScale(.46,.38);b.Position=UDim2.fromScale(.025+(i-1)*.49,.57);b.TextScaled=true;b.TextWrapped=true;b.Parent=frame;buttons[i]=b;b.Activated:Connect(function() remote:FireServer(rev,i) end) end
remote.OnClientEvent:Connect(function(r,msg,choices) rev=r;text.Text=msg;frame.Visible=#choices>0;for i,b in ipairs(buttons) do b.Visible=choices[i]~=nil;b.Text=choices[i] or "" end end)
