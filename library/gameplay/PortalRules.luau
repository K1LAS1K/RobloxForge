--!strict
-- Pure validation helper; server supplies all positions and portal configuration.
local Portal = {}
export type Point = {x: number, y: number, z: number}
export type Definition = {origin: Point, destination: Point, radius: number, enabled: boolean}
local function finite(n: any): boolean
	return type(n) == "number" and n == n and math.abs(n) <= 1000000
end
local function point(p: Point): boolean
	return type(p) == "table" and finite(p.x) and finite(p.y) and finite(p.z)
end
function Portal.resolve(def: Definition, actualPosition: Point, eligible: boolean): Point?
	if eligible ~= true or def.enabled ~= true or not point(actualPosition) or not point(def.origin) or not point(def.destination)
		or not finite(def.radius) or def.radius <= 0 or def.radius > 100 then
		return nil
	end
	local dx,dy,dz=actualPosition.x-def.origin.x,actualPosition.y-def.origin.y,actualPosition.z-def.origin.z
	if dx*dx+dy*dy+dz*dz > def.radius*def.radius then return nil end
	return {x=def.destination.x,y=def.destination.y,z=def.destination.z}
end
return Portal
