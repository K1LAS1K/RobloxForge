local player=game:GetService("Players").LocalPlayer
local CAS=game:GetService("ContextActionService")
local folder=Instance.new("Folder");folder.Name="LocalPuzzle";folder.Parent=workspace
local gui=Instance.new("ScreenGui");gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local status=Instance.new("TextLabel");status.Size=UDim2.fromOffset(320,54);status.Position=UDim2.fromOffset(20,80);status.TextScaled=true;status.TextWrapped=true;status.Parent=gui
local W,H,D=4,10,4;local grid={};local cells={};local active={};local points={};local origin=Vector3.new(0,3,10);local rng=Random.new();local score=0;local lost=false
local shapes={{Vector3.zero,Vector3.new(1,0,0),Vector3.new(-1,0,0)},{Vector3.zero,Vector3.new(1,0,0),Vector3.new(0,1,0),Vector3.new(0,0,1)},{Vector3.zero,Vector3.new(1,0,0),Vector3.new(0,0,1),Vector3.new(1,0,1)},{Vector3.zero,Vector3.new(0,1,0),Vector3.new(0,-1,0),Vector3.new(1,0,0)}}
local pos=Vector3.zero;local color=Color3.new(1,1,1)
local function key(v) return ("%d:%d:%d"):format(v.X,v.Y,v.Z) end
local function worldPos(v) return origin+Vector3.new((v.X-2.5)*2,(v.Y-1)*2,(v.Z-2.5)*2) end
local function cube(v,c)
 local p=Instance.new("Part");p.Anchored=true;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Size=Vector3.new(1.86,1.86,1.86);p.Position=worldPos(v);p.Color=c;p.Parent=folder;return p
end
local function legal(at,shape)
 for _,off in ipairs(shape) do local v=at+off;if v.X<1 or v.X>W or v.Y<1 or v.Y>H or v.Z<1 or v.Z>D or grid[key(v)] then return false end end;return true
end
local function draw()
 for _,p in ipairs(active) do p:Destroy() end;active={}
 if not lost then for _,off in ipairs(points) do active[#active+1]=cube(pos+off,color) end end
 status.Text=lost and ("Game over | Score "..score.." | N reset") or ("Score "..score.." | WASD R/T/Y Space")
end
local function spawn()
 points=table.clone(shapes[rng:NextInteger(1,#shapes)]);pos=Vector3.new(2,H-1,2);color=Color3.fromHSV(rng:NextNumber(),.7,.95);lost=not legal(pos,points);draw()
end
local function clearPlanes()
 local y=1
 while y<=H do
  local full=true;for x=1,W do for z=1,D do if not grid[key(Vector3.new(x,y,z))] then full=false end end end
  if not full then y+=1 else
   local nextGrid={};for _,v in pairs(grid) do if v.pos.Y==y then v.part:Destroy() else if v.pos.Y>y then v.pos-=Vector3.new(0,1,0);v.part.Position=worldPos(v.pos) end;nextGrid[key(v.pos)]=v end end;grid=nextGrid;score+=100
  end
 end
end
local function lock()
 for _,off in ipairs(points) do local v=pos+off;grid[key(v)]={pos=v,part=cube(v,color)} end;score+=10;clearPlanes();spawn()
end
local function move(delta)
 if lost then return false end;if legal(pos+delta,points) then pos+=delta;draw();return true end;return false
end
local function rotate(axis)
 if lost then return end;local nextPoints={}
 for _,v in ipairs(points) do if axis==1 then table.insert(nextPoints,Vector3.new(v.X,-v.Z,v.Y)) elseif axis==2 then table.insert(nextPoints,Vector3.new(v.Z,v.Y,-v.X)) else table.insert(nextPoints,Vector3.new(-v.Y,v.X,v.Z)) end end
 if legal(pos,nextPoints) then points=nextPoints;draw() end
end
local function reset() for _,v in pairs(grid) do v.part:Destroy() end;grid={};score=0;lost=false;spawn() end
local moves={W=Vector3.new(0,0,-1),S=Vector3.new(0,0,1),A=Vector3.new(-1,0,0),D=Vector3.new(1,0,0)}
local function action(_,state,input)
 if state~=Enum.UserInputState.Begin then return Enum.ContextActionResult.Sink end
 local k=input.KeyCode.Name
 if moves[k] then move(moves[k]) elseif k=="R" then rotate(1) elseif k=="T" then rotate(2) elseif k=="Y" then rotate(3) elseif k=="N" then reset() elseif k=="Space" and not lost then for _=1,H do if not move(Vector3.new(0,-1,0)) then break end end;lock() end
 return Enum.ContextActionResult.Sink
end
CAS:BindAction("ForgeStack",action,false,Enum.KeyCode.W,Enum.KeyCode.A,Enum.KeyCode.S,Enum.KeyCode.D,Enum.KeyCode.R,Enum.KeyCode.T,Enum.KeyCode.Y,Enum.KeyCode.Space,Enum.KeyCode.N)
gui.Destroying:Connect(function() CAS:UnbindAction("ForgeStack");folder:Destroy() end)
spawn()
while folder.Parent do task.wait(.75);if not lost and not move(Vector3.new(0,-1,0)) then lock() end end
