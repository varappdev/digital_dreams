--!strict
-- Creates an instance with the given properties. Parents it last, so it never
-- shows half made.

return function(class: string, props: { [string]: any }, parent: Instance?): any
	local object = Instance.new(class) :: any
	if object:IsA("GuiObject") then
		object.BorderSizePixel = 0
	end
	for name, value in props do
		object[name] = value
	end
	object.Parent = parent
	return object
end
