--!strict
-- Explicit lifetime binding for replicated display values; no remote or writes to state.
local UI={}
function UI.bind(value:ValueBase,label:TextLabel,formatValue:(any)->string):()->()
	assert(value:IsA("StringValue") or value:IsA("IntValue") or value:IsA("NumberValue") or value:IsA("BoolValue"),"unsupported value")
	local active=true
	local change:RBXScriptConnection?=nil
	local destroyedValue:RBXScriptConnection?=nil
	local destroyedLabel:RBXScriptConnection?=nil
	local function stop()
		if not active then return end
		active=false
		if change then change:Disconnect() end
		if destroyedValue then destroyedValue:Disconnect() end
		if destroyedLabel then destroyedLabel:Disconnect() end
	end
	local function refresh()
		if not active then return end
		local ok,result=pcall(formatValue,(value :: any).Value)
		if active and ok and type(result)=="string" then label.Text=string.sub(result,1,500) end
	end
	change=value:GetPropertyChangedSignal("Value"):Connect(refresh)
	destroyedValue=value.Destroying:Connect(stop)
	destroyedLabel=label.Destroying:Connect(stop)
	refresh()
	return stop
end
return UI
