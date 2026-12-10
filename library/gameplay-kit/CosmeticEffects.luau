--!strict
-- Original RobloxForge MIT. Local cosmetic effects, no remote listener or asset loading.
local Effects = {}
local Debris = game:GetService("Debris")
local MAX_ACTIVE = 128
local active = 0
local function finite(n: number): boolean
    return n == n and n > -math.huge and n < math.huge
end
function Effects.emit(part: BasePart, amount: number): boolean
    if typeof(part) ~= "Instance" or not part:IsA("BasePart") or not part:IsDescendantOf(workspace) or type(amount) ~= "number" or not finite(amount) then return false end
    local emitter = part:FindFirstChildOfClass("ParticleEmitter")
    if not emitter then return false end
    emitter:Emit(math.clamp(math.floor(amount), 0, 100))
    return true
end
function Effects.tracer(container: Instance, origin: Vector3, target: Vector3, color: Color3, lifetime: number): boolean
    if typeof(container) ~= "Instance" or not container:IsDescendantOf(workspace) or typeof(origin) ~= "Vector3" or typeof(target) ~= "Vector3" or typeof(color) ~= "Color3" or type(lifetime) ~= "number" or not finite(lifetime) or active >= MAX_ACTIVE then return false end
    local distance = (target - origin).Magnitude
    if not finite(distance) or distance < 0.05 or distance > 500 then return false end
    local duration = math.clamp(lifetime, 0.03, 1)
    local part = Instance.new("Part")
    part.Name = "CosmeticTracer"
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = false
    part.Material = Enum.Material.Neon
    part.Color = color
    part.Size = Vector3.new(0.12, 0.12, distance)
    part.CFrame = CFrame.lookAt((origin + target) * 0.5, target)
    active += 1
    part.Parent = container
    Debris:AddItem(part, duration)
    task.delay(duration, function() active = math.max(0, active - 1) end)
    return true
end
return Effects
