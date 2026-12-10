--!strict
local ServerStorage=game:GetService("ServerStorage")
local Grid=require(script.Parent:WaitForChild("GridPlan"))
local tiles=ServerStorage:WaitForChild("Tiles")
local folder=Instance.new("Folder")
folder.Name="GeneratedWorld"
local width,depth,seed=9,9,42
for _,cell in ipairs(Grid.generate(width,depth,seed)) do
	local template=tiles:FindFirstChild(cell.kind)
	assert(template and template:IsA("Model"),"missing local tile")
	local copy=template:Clone()
	-- The source model pivot is its bounding-box center by default. Offset it
	-- by the ground part's position to align all ground surfaces.
	local ground=copy:FindFirstChild("Ground0")
	assert(ground and ground:IsA("BasePart"),"missing ground")
	local delta=Vector3.new(cell.x*32,-1,cell.z*32)-ground.Position
	copy:PivotTo(copy:GetPivot()+delta)
	copy.Name=string.format("%s_%d_%d",cell.kind,cell.x,cell.z)
	copy.Parent=folder
end
folder.Parent=workspace
