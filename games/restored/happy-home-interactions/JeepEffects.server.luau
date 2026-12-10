-- Jeep cosmetic feedback: original RobloxForge replacement, no destructive physics.
local model=script.Parent
local seat=model:FindFirstChild("VehicleSeat")
local pipe=model:FindFirstChild("ExhaustPipe")
if not seat or not seat:IsA("VehicleSeat") or not pipe then return end
local smoke=pipe:FindFirstChildOfClass("Smoke")
local fire=pipe:FindFirstChildOfClass("Fire")
local headL=model:FindFirstChild("Headlight_Left")
local headR=model:FindFirstChild("Headlight_Right")
local brakeL=model:FindFirstChild("Brakelight_Left")
local brakeR=model:FindFirstChild("Brakelight_Right")
if not smoke or not fire or not headL or not headR or not brakeL or not brakeR then return end
if not (headL:IsA("BasePart") and headR:IsA("BasePart") and brakeL:IsA("BasePart") and brakeR:IsA("BasePart")) then return end
local offL,offR=headL.Color,headR.Color
local previousThrottle=0
local brakeUntil=0
while model:IsDescendantOf(workspace) and seat:IsDescendantOf(model) do
    local occupied=seat.Occupant~=nil
    local throttle=if occupied then seat.ThrottleFloat else 0
    if previousThrottle>0.1 and throttle<=0.1 then brakeUntil=os.clock()+0.9 end
    local reverse=occupied and throttle<-.1
    local braking=occupied and not reverse and os.clock()<brakeUntil
    headL.Color=if occupied then Color3.new(1,1,1) else offL
    headR.Color=if occupied then Color3.new(1,1,1) else offR
    local c=if reverse then Color3.new(1,1,1) elseif braking then Color3.fromRGB(255,20,20) else Color3.fromRGB(85,40,35)
    brakeL.Color=c; brakeR.Color=c
    smoke.Enabled=occupied
    smoke.Opacity=if throttle>.1 then .5 else .1
    fire.Size=3
    fire.Enabled=occupied and throttle>.1
    previousThrottle=throttle
    task.wait(.15)
end
if smoke.Parent then smoke.Enabled=false end
if fire.Parent then fire.Enabled=false end
