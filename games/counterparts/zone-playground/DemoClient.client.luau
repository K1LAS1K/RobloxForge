local p=game:GetService("Players").LocalPlayer
local g=Instance.new("ScreenGui");g.ResetOnSpawn=false;g.Parent=p:WaitForChild("PlayerGui")
local t=Instance.new("TextLabel");t.Size=UDim2.fromOffset(220,40);t.Position=UDim2.fromOffset(16,80);t.TextScaled=true;t.Parent=g
local function update() t.Text="Region: "..(p:GetAttribute("ForgeZone") or "Outside") end
p:GetAttributeChangedSignal("ForgeZone"):Connect(update);update()
