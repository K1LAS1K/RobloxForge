--!strict
-- Original local keyframe sampler. Frames use Vector3 studs and Euler degrees.
-- Call from your own bounded update loop. No networking or automatic execution.
local Sampler = {}
export type Frame = {time: number, position: Vector3, rotation: Vector3}
function Sampler.sample(frames: {Frame}, time: number): CFrame
	assert(#frames > 0 and time == time and math.abs(time) < math.huge, "invalid animation")
	for i = 2, #frames do
		assert(frames[i].time > frames[i-1].time, "frames must be strictly ordered")
	end
	local function cf(f: Frame): CFrame
		local r = f.rotation * (math.pi/180)
		return CFrame.new(f.position) * CFrame.Angles(r.X,r.Y,r.Z)
	end
	if time <= frames[1].time then return cf(frames[1]) end
	for i = 2, #frames do
		local a,b = frames[i-1],frames[i]
		if time <= b.time then
			return cf(a):Lerp(cf(b), (time-a.time)/(b.time-a.time))
		end
	end
	return cf(frames[#frames])
end
return Sampler
