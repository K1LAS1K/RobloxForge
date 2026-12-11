--!strict
local player=game:GetService("Players").LocalPlayer
local gui=Instance.new("ScreenGui")
gui.Name="GuardEscapeHUD"; gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local label=Instance.new("TextLabel")
label.Size=UDim2.new(1,-24,0,104)
label.Position=UDim2.fromOffset(12,12)
label.BackgroundColor3=Color3.fromRGB(24,31,44)
label.TextColor3=Color3.fromRGB(240,248,255)
label.Font=Enum.Font.GothamMedium
label.TextSize=18; label.TextWrapped=true
label.Parent=gui
local limit=Instance.new("UISizeConstraint")
limit.MaxSize=Vector2.new(420,104); limit.Parent=label
local corner=Instance.new("UICorner")
corner.CornerRadius=UDim.new(0,12); corner.Parent=label
local function refresh()
	label.Text=string.format("GUARD ESCAPE | Escapes: %d\nSentinel: %s\nAvoid the drone and reach the green exit.",player:GetAttribute("ForgeEscapeCount") or 0,workspace:GetAttribute("ForgeGuardPhase") or "patrol")
end
workspace:GetAttributeChangedSignal("ForgeGuardPhase"):Connect(refresh)
player:GetAttributeChangedSignal("ForgeEscapeCount"):Connect(refresh)
refresh()
