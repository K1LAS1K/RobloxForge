local Players=game:GetService("Players")
local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local gui=Instance.new("ScreenGui");gui.Name="BlockPractice";gui.ResetOnSpawn=false;gui.Parent=Players.LocalPlayer:WaitForChild("PlayerGui")
local W,H=11,23
local frame=Instance.new("Frame");frame.Size=UDim2.fromScale(.35,.84);frame.Position=UDim2.fromScale(.325,.09);frame.BackgroundColor3=Color3.fromRGB(20,29,46);frame.Parent=gui
local aspect=Instance.new("UIAspectRatioConstraint");aspect.AspectRatio=W/H;aspect.Parent=frame
local status=Instance.new("TextLabel");status.Size=UDim2.fromScale(.96,.07);status.Position=UDim2.fromScale(.02,.01);status.TextScaled=true;status.TextWrapped=true;status.BackgroundColor3=Color3.fromRGB(28,43,59);status.TextColor3=Color3.new(1,1,1);status.Parent=gui
local colors={Color3.fromRGB(51,184,215),Color3.fromRGB(239,202,71),Color3.fromRGB(90,111,225),Color3.fromRGB(238,150,60),Color3.fromRGB(177,90,214),Color3.fromRGB(222,75,80),Color3.fromRGB(80,200,107)}
local shapes={{{-1,0},{0,0},{1,0},{2,0}},{{0,0},{1,0},{0,1},{1,1}},{{-1,0},{0,0},{1,0},{-1,1}},{{-1,0},{0,0},{1,0},{1,1}},{{-1,0},{0,0},{1,0},{0,1}},{{-1,0},{0,0},{0,1},{1,1}},{{0,0},{1,0},{-1,1},{0,1}}}
local cells={};for y=1,H do cells[y]={};for x=1,W do local p=Instance.new("Frame");p.BorderSizePixel=1;p.BorderColor3=Color3.fromRGB(35,47,63);p.Size=UDim2.fromScale(1/W,1/H);p.Position=UDim2.fromScale((x-1)/W,(y-1)/H);p.Parent=frame;cells[y][x]=p end end
local grid,bag={},{};local rng=Random.new();local kind,shape,px,py,nextKind,held;local swapped=false;local score,lines,energy=0,0,0;local focus,lost,paused=false,false,false
local function pick() if #bag==0 then for i=1,7 do bag[i]=i end;for i=7,2,-1 do local j=rng:NextInteger(1,i);bag[i],bag[j]=bag[j],bag[i] end end;return table.remove(bag) end
local function legal(x,y,s) for _,a in ipairs(s) do local xx,yy=x+a[1],y+a[2];if xx<1 or xx>W or yy<1 or yy>H or grid[yy][xx] then return false end end;return true end
local function spawn(k) kind=k;shape=shapes[k];px=5;py=1;lost=not legal(px,py,shape) end
local function draw()
 for y=1,H do for x=1,W do cells[y][x].BackgroundColor3=grid[y][x] and colors[grid[y][x]] or Color3.fromRGB(20,29,46) end end
 if not lost then for _,a in ipairs(shape) do cells[py+a[2]][px+a[1]].BackgroundColor3=colors[kind] end end
 status.Text=lost and "Game over | N reset" or ("Score %d | Lines %d | Focus %d%% | Hold %s | Next %d"):format(score,lines,math.floor(energy),held or "-",nextKind)
end
local function reset() grid={};for y=1,H do grid[y]={} end;bag={};held=nil;swapped=false;score=0;lines=0;energy=0;focus=false;spawn(pick());nextKind=pick();draw() end
local function lock()
 for _,a in ipairs(shape) do grid[py+a[2]][px+a[1]]=kind end
 local y=H;local cleared=0
 while y>=1 do local full=true;for x=1,W do if not grid[y][x] then full=false;break end end
 if full then table.remove(grid,y);table.insert(grid,1,{});cleared+=1 else y-=1 end end
 score+=cleared*cleared*100*(focus and 2 or 1)+10;lines+=cleared;swapped=false;spawn(nextKind);nextKind=pick()
end
local function move(dx,dy) if legal(px+dx,py+dy,shape) then px+=dx;py+=dy;return true end;return false end
local function action(_,state,input)
 if state~=Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
 local k=input.KeyCode.Name
 if k=="N" then reset();return Enum.ContextActionResult.Sink end
 if lost or paused then return Enum.ContextActionResult.Sink end
 if k=="Left" then move(-1,0) elseif k=="Right" then move(1,0) elseif k=="Down" then if not move(0,1) then lock() end elseif k=="Up" and kind~=2 then local s={};for i,a in ipairs(shape) do s[i]={-a[2],a[1]} end;for _,d in ipairs({0,-1,1,-2,2}) do if legal(px+d,py,s) then px+=d;shape=s;break end end
 elseif k=="Space" then for _=1,H do if not move(0,1) then break end end;lock()
 elseif k=="R" and not swapped then local old=kind;if held then spawn(held) else spawn(nextKind);nextKind=pick() end;held=old;swapped=true
 elseif k=="F" and energy>0 then focus=not focus end;draw();return Enum.ContextActionResult.Sink
end
CAS:BindAction("ForgeBlocks",action,false,Enum.KeyCode.Left,Enum.KeyCode.Right,Enum.KeyCode.Down,Enum.KeyCode.Up,Enum.KeyCode.Space,Enum.KeyCode.R,Enum.KeyCode.F,Enum.KeyCode.N)
UIS.WindowFocusReleased:Connect(function() paused=true end);UIS.WindowFocused:Connect(function() paused=false end)
reset();local elapsed=0
while gui.Parent do local dt=math.min(task.wait(.1),.3);if not lost and not paused and not UIS:GetFocusedTextBox() then if focus then energy=math.max(0,energy-3*dt);if energy<=0 then focus=false end else energy=math.min(100,energy+dt);elapsed+=dt;if elapsed>=math.max(.16,.8-lines*.015) then elapsed=0;if not move(0,1) then lock() end end end;draw() end end
