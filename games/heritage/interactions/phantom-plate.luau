-- Original bounded-per-plate replacement; source cadence 2s, 10% chance, 5s disappearance.
local TweenService=game:GetService("TweenService")
local plate=script.Parent
if not plate:IsA("BasePart") then return end
local color,transparency,collide=plate.Color,plate.Transparency,plate.CanCollide
local rng=Random.new()
while plate:IsDescendantOf(workspace) do
	task.wait(2)
	if not plate:IsDescendantOf(workspace) then break end
	if rng:NextInteger(1,10)==5 then
		plate.Color=Color3.fromRGB(28,29,34)
		task.wait(0.5)
		if not plate:IsDescendantOf(workspace) then break end
		local tween=TweenService:Create(plate,TweenInfo.new(1),{Transparency=1})
		tween:Play();task.wait(1)
		if not plate:IsDescendantOf(workspace) then break end
		plate.CanCollide=false;task.wait(5)
		if not plate:IsDescendantOf(workspace) then break end
		plate.CanCollide=collide;plate.Transparency=transparency;plate.Color=color
	end
end
