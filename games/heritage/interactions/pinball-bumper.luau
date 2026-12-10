-- POINTS and UP injected from the reviewed source slot. Only server-owned table balls count.
local pad=script.Parent
local folder=workspace:WaitForChild("ForgePinballs",15)
local total=workspace:WaitForChild("ForgePinballScore",15)
if not pad:IsA("BasePart") or not folder or not total or not total:IsA("IntValue") then return end
local last=setmetatable({},{__mode="k"})
local oldColor=pad.Color
local flash=0
pad.CanTouch=true
pad.Touched:Connect(function(ball)
	if ball.Parent~=folder or ball.Name~="ForgeBall" or not ball:IsA("BasePart") or ball.Anchored or ball:GetNetworkOwner()~=nil then return end
	if (last[ball] or 0)>os.clock() or (ball.Position-pad.Position).Magnitude>(ball.Size.Magnitude+pad.Size.Magnitude)/2+3 then return end
	last[ball]=os.clock()+0.5
	local delta=ball.Position-pad.Position
	if UP then ball.AssemblyLinearVelocity=Vector3.new(0,100,0)
	elseif delta.Magnitude>0.01 then ball.AssemblyLinearVelocity=delta.Unit*150 end
	total.Value=math.min(999999,total.Value+POINTS)
	flash+=1;local generation=flash;pad.Color=Color3.fromRGB(230,75,60)
	task.delay(0.5,function() if generation==flash and pad.Parent then pad.Color=oldColor end end)
end)
