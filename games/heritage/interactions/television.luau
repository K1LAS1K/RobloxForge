-- Offline 3s television flicker replacing two source remote decal URLs.
local screen=script.Parent
if not screen:IsA("BasePart") then return end
local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Turn on TV";prompt.MaxActivationDistance=10;prompt.Parent=screen
local color,material=screen.Color,screen.Material
local busy=false
prompt.Triggered:Connect(function(p)
	local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
	if busy or not r or not h or h.Health<=0 or (r.Position-screen.Position).Magnitude>12 then return end
	busy=true;screen.Material=Enum.Material.Neon
	for i=1,15 do
		if not screen.Parent then return end
		screen.Color=if i%2==0 then Color3.fromRGB(50,70,100) else Color3.fromRGB(175,205,230)
		task.wait(0.2)
	end
	screen.Material=material;screen.Color=color;busy=false
end)
