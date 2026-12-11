--!strict
local player=game:GetService("Players").LocalPlayer
local gui=Instance.new("ScreenGui")
gui.Name="HarvestHUD";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.Size=UDim2.new(1,-24,0,242);panel.Position=UDim2.fromOffset(12,12)
panel.BackgroundColor3=Color3.fromRGB(29,48,36);panel.Parent=gui
local max=Instance.new("UISizeConstraint");max.MaxSize=Vector2.new(420,242);max.Parent=panel
local text=Instance.new("TextLabel")
text.Size=UDim2.new(1,-16,1,-16);text.Position=UDim2.fromOffset(8,8)
text.BackgroundTransparency=1;text.TextColor3=Color3.fromRGB(240,249,228)
text.Font=Enum.Font.Gotham;text.TextSize=16;text.TextWrapped=true
text.TextXAlignment=Enum.TextXAlignment.Left;text.TextYAlignment=Enum.TextYAlignment.Top;text.Parent=panel
local keys={"FarmSlot","FarmNotice","Farm_coins","Farm_wheatSeed","Farm_berrySeed","Farm_wheat","Farm_berry","Farm_water","FarmQuest"}
local function number(key) return player:GetAttribute(key) or 0 end
local function draw()
	local slot=number("FarmSlot")
	text.Text=string.format("HARVEST VALLEY\nFarm: %s | Coins: %d | Water: %d/12\nSeeds — Wheat %d | Berry %d\nProduce — Wheat %d | Berry %d\n%s\nQuest: %s\nPlant, water, harvest, sell. Refill at the well.",
		if slot>0 then tostring(slot) else "waiting",number("Farm_coins"),number("Farm_water"),number("Farm_wheatSeed"),number("Farm_berrySeed"),
		number("Farm_wheat"),number("Farm_berry"),player:GetAttribute("FarmNotice") or "Loading",player:GetAttribute("FarmQuest") or "Waiting for farm")
end
for _,key in keys do player:GetAttributeChangedSignal(key):Connect(draw) end
draw()
