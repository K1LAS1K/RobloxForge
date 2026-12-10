--!strict
-- Compute an allowed upward impulse target; no networking or automatic physics writes.
local Launch = {}
function Launch.velocity(current: Vector3, speed: number, eligible: boolean): Vector3?
	if eligible ~= true or typeof(current) ~= "Vector3" or type(speed) ~= "number"
		or speed ~= speed or speed < 1 or speed > 200 then return nil end
	for _, component in ipairs({current.X,current.Y,current.Z}) do
		if component ~= component or math.abs(component) > 1000 then return nil end
	end
	return Vector3.new(current.X, math.max(current.Y,speed), current.Z)
end
return Launch
