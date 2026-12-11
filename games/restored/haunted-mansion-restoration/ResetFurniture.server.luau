-- Restore a reviewed map group; never clone executable content.
local name="RegenFurniture"
local model=workspace:FindFirstChild(name)
if not model or not model:IsA("Model") then return end
local backup=model:Clone()
if not backup then return end
for _,v in ipairs(backup:GetDescendants()) do
 if v:IsA("LuaSourceContainer") then v:Destroy() end
end
while script.Parent do
 task.wait(360)
 if not script.Parent then break end
 local new=backup:Clone()
 if not new then break end
 if model.Parent==workspace then model:Destroy() end
 new.Parent=workspace
 model=new
end
backup:Destroy()
