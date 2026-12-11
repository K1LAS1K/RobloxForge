-- Cauldron grants a bounded heal and a temporary cosmetic color.
local Players=game:GetService("Players")
local brew=script.Parent:FindFirstChild("Brew")
if not brew or not brew:IsA("BasePart") then return end
local last=setmetatable({}, {__mode="k"})
brew.Touched:Connect(function(hit)
 local c=hit:FindFirstAncestorOfClass("Model")
 local h=c and c:FindFirstChildOfClass("Humanoid")
 local head=c and c:FindFirstChild("Head")
 if not h or not Players:GetPlayerFromCharacter(c) or h.Health<=0 or not head or not head:IsA("BasePart") then return end
 local now=os.clock()
 if now-(last[h] or -math.huge)<15 then return end
 last[h]=now
 h.Health=math.min(h.MaxHealth,h.Health+20)
 local color=head.Color
 local changed=Color3.fromRGB(117,209,106)
 head.Color=changed
 task.delay(5,function() if head.Parent==c and head.Color==changed then head.Color=color end end)
end)
