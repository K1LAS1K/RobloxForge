--!strict
local player=game:GetService("Players").LocalPlayer
local world=workspace:WaitForChild("CrystalDefense")
local gui=Instance.new("ScreenGui")
gui.Name="DefenseHUD";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local panel=Instance.new("Frame")
panel.Size=UDim2.new(1,-24,0,196);panel.Position=UDim2.fromOffset(12,12)
panel.BackgroundColor3=Color3.fromRGB(19,29,45);panel.Parent=gui
local max=Instance.new("UISizeConstraint");max.MaxSize=Vector2.new(420,196);max.Parent=panel
local text=Instance.new("TextLabel")
text.Size=UDim2.new(1,-16,1,-16);text.Position=UDim2.fromOffset(8,8)
text.BackgroundTransparency=1;text.TextColor3=Color3.fromRGB(230,244,255)
text.Font=Enum.Font.Gotham;text.TextSize=17;text.TextWrapped=true
text.TextXAlignment=Enum.TextXAlignment.Left;text.TextYAlignment=Enum.TextYAlignment.Top;text.Parent=panel
local fields={"Phase","Wave","Lives","Coins","Towers","Upgrades","Active","Seconds"}
local function draw()
	text.Text=string.format("CRYSTAL DEFENSE\n%s | Wave %d/5 | %ds\nBase HP: %d | Team coins: %d\nTowers: %d/8 | Upgrades: %d | Enemies: %d\nBuild / upgrade: E | Target: Q\nSell: R (between waves only). Protect the crystal!",
		world:GetAttribute("Phase") or "waiting",world:GetAttribute("Wave") or 0,world:GetAttribute("Seconds") or 0,
		world:GetAttribute("Lives") or 20,world:GetAttribute("Coins") or 0,world:GetAttribute("Towers") or 0,world:GetAttribute("Upgrades") or 0,world:GetAttribute("Active") or 0)
end
for _,key in fields do world:GetAttributeChangedSignal(key):Connect(draw) end
draw()
