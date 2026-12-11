local p=game:GetService("Players").LocalPlayer
local folder=Instance.new("Folder");folder.Name="LocalDecor";folder.Parent=workspace
local gui=Instance.new("ScreenGui");gui.ResetOnSpawn=false;gui.Parent=p:WaitForChild("PlayerGui")
local label=Instance.new("TextLabel");label.Size=UDim2.fromOffset(240,40);label.Position=UDim2.fromOffset(16,80);label.TextScaled=true;label.Parent=gui
local cells={}
while folder.Parent do
 local r=p.Character and p.Character:FindFirstChild("HumanoidRootPart");local wanted={}
 if r then
  local x,z=math.floor(r.Position.X/20+.5),math.floor(r.Position.Z/20+.5)
  for a=math.max(-3,x-1),math.min(3,x+1) do for b=math.max(-3,z-1),math.min(3,z+1) do wanted[a..":"..b]={a,b} end end
 end
 for k,f in pairs(cells) do if not wanted[k] then f:Destroy();cells[k]=nil end end
 local count=0
 for k,c in pairs(wanted) do
  count+=1
  if not cells[k] then
   local f=Instance.new("Folder");f.Name=k;f.Parent=folder;cells[k]=f
   local rng=Random.new((c[1]+4)*1009+(c[2]+4)*197)
   for i=1,7 do
    local t=Instance.new("Part");t.Anchored=true;t.CanCollide=false;t.CanTouch=false;t.CanQuery=false
    local h=rng:NextNumber(2,8);t.Size=Vector3.new(2,h,2);t.Position=Vector3.new(c[1]*20+rng:NextNumber(-8,8),h/2,c[2]*20+rng:NextNumber(-8,8));t.Color=Color3.fromHSV(.3,.5,rng:NextNumber(.4,.9));t.Parent=f
   end
  end
 end
 label.Text=("Chunks %d/9 | %d props"):format(count,count*7)
 task.wait(.3)
end
