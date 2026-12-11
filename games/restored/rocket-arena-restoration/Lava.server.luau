-- Server-only lava contact replacement.
local Players=game:GetService("Players")
local part=script.Parent
assert(part:IsA("BasePart") and part.Name=="Lava")
local last=setmetatable({}, {__mode="k"})
part.Touched:Connect(function(hit)
 local char=hit:FindFirstAncestorOfClass("Model")
 local h=char and char:FindFirstChildOfClass("Humanoid")
 if not h or not Players:GetPlayerFromCharacter(char) or h.Health<=0 then return end
 local now=os.clock()
 if now-(last[h] or -math.huge)<1 then return end
 last[h]=now
 h:TakeDamage(1000)
end)
