-- Low-frequency atmospheric color transition, no audio IDs or strobe.
local TweenService=game:GetService("TweenService")
local box=script.Parent
local parts={}
for _,name in ipairs({"A","B","C","D","E"}) do
 local p=box:FindFirstChild(name)
 if p and p:IsA("BasePart") then parts[p]=p.Color end
end
while script.Parent==box and box.Parent do
 task.wait(18+math.random()*12)
 if not box.Parent then break end
 for p,color in pairs(parts) do if p.Parent then TweenService:Create(p,TweenInfo.new(2),{Color=color:Lerp(Color3.fromRGB(95,110,150),.35)}):Play() end end
 task.wait(3)
 for p,color in pairs(parts) do if p.Parent then TweenService:Create(p,TweenInfo.new(3),{Color=color}):Play() end end
end
