# UI bindings

ValueLabel binds a StringValue, IntValue, NumberValue or BoolValue to a TextLabel with a trusted formatter and explicit disconnect callback. It automatically disconnects when either object is destroyed; it does not create a GUI, mutate authoritative data or execute remote calls. Use a short non-yielding formatter; call the returned function on screen teardown. Roblox Studio testing pending.
