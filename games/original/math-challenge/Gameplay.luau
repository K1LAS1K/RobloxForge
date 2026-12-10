-- QuizSession source is embedded above this body in the generated independent place.
local Players=game:GetService("Players")
local rng=Random.new()
local states={}
local function text(p,msg)
	local pg=p:FindFirstChildOfClass("PlayerGui");if not pg then return end
	local g=pg:FindFirstChild("MathChallengeHUD")
	if not g then
		g=Instance.new("ScreenGui");g.Name="MathChallengeHUD";g.ResetOnSpawn=false
		local l=Instance.new("TextLabel");l.Name="Status";l.Size=UDim2.new(0.9,0,0,118);l.Position=UDim2.new(0.05,0,0,10);l.BackgroundColor3=Color3.fromRGB(26,36,54);l.TextColor3=Color3.new(1,1,1);l.TextWrapped=true;l.TextScaled=true;l.Parent=g;g.Parent=pg
	end
	g.Status.Text=msg
end
local function valid(p,pad)
	local c=p.Character;local r=c and c:FindFirstChild("HumanoidRootPart");local h=c and c:FindFirstChildOfClass("Humanoid")
	return r and h and h.Health>0 and (r.Position-pad.Position).Magnitude<=14
end
local function setup(p)
	if states[p] then return end
	states[p]=Quiz.new()
	local f=Instance.new("Folder");f.Name="leaderstats";f.Parent=p
	local v=Instance.new("IntValue");v.Name="Score";v.Parent=f
end
Players.PlayerAdded:Connect(setup);for _,p in Players:GetPlayers() do setup(p) end
Players.PlayerRemoving:Connect(function(p) states[p]=nil end)
local pads=workspace:WaitForChild("AnswerPads")
for i=1,4 do
	local pad=pads:WaitForChild("Answer"..i)
	local prompt=Instance.new("ProximityPrompt");prompt.ActionText="Answer "..string.char(64+i);prompt.MaxActivationDistance=12;prompt.Parent=pad
	prompt.Triggered:Connect(function(p)
		local s=states[p];local q=s and s.question
		if not q or not valid(p,pad) then return end
		local ok,reason,points=Quiz.submit(s,q.id,i,os.clock())
		if ok then p.leaderstats.Score.Value=s.score;text(p,reason.." | +"..points.." | Score "..s.score) end
	end)
end
while task.wait(0.25) do
	local now=os.clock()
	for p,s in states do
		if Quiz.expire(s,now) then text(p,"Time expired | Score "..s.score) end
		if not s.question then Quiz.issue(s,now,function(lo,hi) return rng:NextInteger(lo,hi) end) end
		local q=s.question
		if q then
			text(p,string.format("%d + %d = ?   |   %ds\nA: %d    B: %d    C: %d    D: %d\nScore: %d | Streak: %d",q.a,q.b,math.max(0,math.ceil(q.deadline-now)),q.choices[1],q.choices[2],q.choices[3],q.choices[4],s.score,s.streak))
		end
	end
end
