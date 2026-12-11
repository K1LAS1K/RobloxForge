--!strict
-- Original casual control-point example. No client remotes or persistent rewards.
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local TeamRoster = require(script.Parent:WaitForChild("TeamRoster"))
local TeamScore = require(script.Parent:WaitForChild("TeamScore"))
local CapturePoint = require(script.Parent:WaitForChild("CapturePoint"))
local roster = TeamRoster.new({Blue=8,Red=8})
local teamObjects = {}
local colors = {Blue=Color3.fromRGB(64,150,255),Red=Color3.fromRGB(240,80,85)}
local spawnPositions = {Blue=Vector3.new(-38,1,0),Red=Vector3.new(38,1,0)}
local folder = Instance.new("Folder")
folder.Name = "ControlArena"
folder.Parent = workspace
for _, name in {"Blue","Red"} do
	local team = Instance.new("Team")
	team.Name = name
	team.TeamColor = BrickColor.new(if name == "Blue" then "Bright blue" else "Bright red")
	team.AutoAssignable = false
	team.Parent = Teams
	teamObjects[name] = team
	local pad = Instance.new("SpawnLocation")
	pad.Name = name.."Spawn"
	pad.Size = Vector3.new(8,1,8)
	pad.Position = spawnPositions[name]
	pad.Anchored = true
	pad.Neutral = false
	pad.TeamColor = team.TeamColor
	pad.AllowTeamChangeOnTouch = false
	pad.Color = colors[name]
	pad.Parent = folder
end
local zone = Instance.new("Part")
zone.Name = "ControlPoint"
zone.Size = Vector3.new(22,0.4,22)
zone.Position = Vector3.new(0,0.2,0)
zone.Anchored = true
zone.CanCollide = false
zone.CanTouch = false
zone.Material = Enum.Material.Neon
zone.Color = Color3.fromRGB(130,140,160)
zone.Parent = folder

local function add(player)
	if player.Parent ~= Players then return end
	local name = roster.autoAssign(player.UserId)
	player.Neutral = name == nil
	player.Team = if name then teamObjects[name] else nil
	player:SetAttribute("ForgeArenaTeam",name or "Spectator")
end
Players.PlayerAdded:Connect(add)
Players.PlayerRemoving:Connect(function(player) roster.remove(player.UserId) end)
for _, player in Players:GetPlayers() do add(player) end

local function teamReady()
	local counts = roster.snapshot().counts
	return counts.Blue > 0 and counts.Red > 0
end
local function occupancy()
	local counts = {Blue=0,Red=0}
	for _, player in Players:GetPlayers() do
		local name = roster.teamOf(player.UserId)
		local character = player.Character
		if name and character and character:IsDescendantOf(workspace) then
			local root = character:FindFirstChild("HumanoidRootPart")
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if root and root:IsA("BasePart") and humanoid and humanoid.Health > 0 then
				local offset = root.Position-zone.Position
				if math.abs(offset.X) <= 11 and math.abs(offset.Z) <= 11 and offset.Y >= 0 and offset.Y <= 9 then
					counts[name] += 1
				end
			end
		end
	end
	return counts
end
local function publish(phase, blue, red, remaining, owner, pointPhase, winner, progress)
	workspace:SetAttribute("ForgeArenaPhase",phase)
	workspace:SetAttribute("ForgeArenaBlue",blue)
	workspace:SetAttribute("ForgeArenaRed",red)
	workspace:SetAttribute("ForgeArenaTime",math.max(0,math.ceil(remaining)))
	workspace:SetAttribute("ForgeArenaOwner",owner or "Neutral")
	workspace:SetAttribute("ForgeArenaPoint",pointPhase)
	workspace:SetAttribute("ForgeArenaWinner",winner or "")
	workspace:SetAttribute("ForgeArenaProgress",math.floor(progress*100))
	zone.Color = if pointPhase == "contested" then Color3.fromRGB(240,190,50)
		elseif owner then colors[owner] else Color3.fromRGB(130,140,160)
end
local phase = "waiting"
local deadline = 0
local score, point = nil, nil
local last = time()
local result = nil
while true do
	task.wait(0.25)
	local now = time()
	local dt = math.clamp(now-last,0,0.5)
	last = now
	-- Assign spectators when capacity becomes available.
	for _, player in Players:GetPlayers() do
		if not roster.teamOf(player.UserId) then add(player) end
	end
	if phase == "waiting" then
		publish(phase,0,0,0,nil,"empty",nil,0)
		if teamReady() then phase, deadline = "intermission",now+8 end
	elseif phase == "intermission" then
		publish(phase,0,0,deadline-now,nil,"empty",nil,0)
		if not teamReady() then phase = "waiting"
		elseif now >= deadline then
			score = TeamScore.new({"Blue","Red"},15,now,90)
			point = CapturePoint.new({"Blue","Red"},3,1)
			phase = "playing"
		end
	elseif phase == "playing" then
		if not teamReady() then
			phase, score, point = "waiting",nil,nil
		else
			local before = score.snapshot(now)
			if before.phase == "playing" then
				local team, points = point.step(occupancy(),dt)
				if team and points > 0 then score.add(team,points,now) end
			end
			local s = score.snapshot(now)
			local c = point.snapshot()
			publish(phase,s.scores.Blue,s.scores.Red,s.remaining,c.owner,c.phase,nil,c.progress/3)
			if s.phase == "finished" then
				result,phase,deadline = s,"results",now+8
			end
		end
	else
		publish("results",result.scores.Blue,result.scores.Red,deadline-now,nil,"empty",result.winner or "Draw",0)
		if now >= deadline then phase,score,point,result = "waiting",nil,nil,nil end
	end
end
