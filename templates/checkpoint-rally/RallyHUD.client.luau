--!strict
local player=game:GetService("Players").LocalPlayer
local gui=Instance.new("ScreenGui")
gui.Name="RallyHUD";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.Size=UDim2.new(1,-24,0,248);panel.Position=UDim2.fromOffset(12,12)
panel.BackgroundColor3=Color3.fromRGB(24,32,44);panel.Parent=gui
local max=Instance.new("UISizeConstraint")
max.MaxSize=Vector2.new(380,248);max.Parent=panel
local label=Instance.new("TextLabel")
label.Size=UDim2.new(1,-16,1,-16);label.Position=UDim2.fromOffset(8,8)
label.BackgroundTransparency=1;label.TextColor3=Color3.fromRGB(240,246,255)
label.TextSize=16;label.TextWrapped=true;label.TextXAlignment=Enum.TextXAlignment.Left
label.TextYAlignment=Enum.TextYAlignment.Top;label.Font=Enum.Font.Gotham;label.Parent=panel
local fields={"RallyPhase","RallyReason","RallyElapsed","RallyNextGate","RallyLaps","RallyBest","RallyFinishes","RallyBoard"}
local function draw()
	local phase=player:GetAttribute("RallyPhase") or "unavailable"
	local best=player:GetAttribute("RallyBest")
	local bestText=if type(best)=="number" then string.format("%.3fs",best) else "--"
	local reason=player:GetAttribute("RallyReason") or ""
	label.Text=string.format("CHECKPOINT RALLY\n%s | %.1fs | Lap %d/2 | Gate %d\nBest %s | Finishes %d\nStand at the green start pad to begin.\nSERVER TOP 5\n%s\n%s",
		phase,player:GetAttribute("RallyElapsed") or 0,player:GetAttribute("RallyLaps") or 0,player:GetAttribute("RallyNextGate") or 1,bestText,player:GetAttribute("RallyFinishes") or 0,player:GetAttribute("RallyBoard") or "No finishes yet",reason)
end
for _,name in fields do player:GetAttributeChangedSignal(name):Connect(draw) end
draw()
