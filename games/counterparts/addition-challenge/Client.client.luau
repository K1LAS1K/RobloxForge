local p=game:GetService("Players").LocalPlayer
local r=game:GetService("ReplicatedStorage"):WaitForChild("ForgeAddition",15);if not r then return end
local gui=Instance.new("ScreenGui");gui.ResetOnSpawn=false;gui.Parent=p:WaitForChild("PlayerGui")
local id=0;local active=false;local endAt=0
local function button(name,x,y,w,h)
 local b=Instance.new("TextButton");b.Text=name;b.Size=UDim2.fromScale(w,h);b.Position=UDim2.fromScale(x,y);b.TextScaled=true;b.BackgroundColor3=Color3.fromRGB(53,91,122);b.TextColor3=Color3.new(1,1,1);b.Parent=gui;return b
end
for i,m in ipairs({"Classic","Blitz","Zen","Survival","TimeAttack"}) do local b=button(m,.025+(i-1)*.19,.15,.18,.08);b.Activated:Connect(function() r:FireServer("Start",m) end) end
local problem=button("Choose mode",.15,.30,.7,.14);local score=button("",.15,.45,.7,.07)
local answer=Instance.new("TextBox");answer.Size=UDim2.fromScale(.45,.10);answer.Position=UDim2.fromScale(.15,.57);answer.PlaceholderText="Answer";answer.Text="";answer.TextScaled=true;answer.ClearTextOnFocus=false;answer.Parent=gui
local submit=button("Submit",.62,.57,.23,.10);local timer=button("",.15,.71,.7,.07)
local function send() local n=tonumber(answer.Text);if active and n then r:FireServer("Answer",n,id);answer.Text="" end end
submit.Activated:Connect(send);answer.FocusLost:Connect(function(enter) if enter then send() end end)
r.OnClientEvent:Connect(function(mode,rev,a,b,s,streak,time,playing,msg)
 id=rev;active=playing;endAt=os.clock()+time;problem.Text=playing and ("%d + %d = ?"):format(a,b) or "Round over";score.Text=("%s | Score %d | Streak %d | %s"):format(mode,s,streak,msg)
end)
while gui.Parent do timer.Text=active and ("%ds"):format(math.ceil(math.max(0,endAt-os.clock()))) or "Select mode";task.wait(.2) end
