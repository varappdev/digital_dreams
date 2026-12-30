--!strict
-- Mockup of the loading screen, menu and travel screen. Set the "Stage"
-- attribute on the Mockup ScreenGui to hold one: start, room, loading, menu,
-- selected or travel. Unset, it plays through once and Play works.
-- For tests, set "NoArt" or "Still" on this script before playing to see
-- it without its pictures or with Reduced Motion.

local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local NIGHT = Color3.fromRGB(13, 15, 19)
local INK = Color3.fromRGB(20, 32, 66)
local CREAM = Color3.fromRGB(244, 236, 216)
local AMBER = Color3.fromRGB(255, 206, 92)
local WHITE = Color3.fromRGB(255, 255, 255)
local ROOM = UDim2.fromScale(1024 / 352, 896 / 264)
local MIDDLE = Vector2.new(0.5, 0.5)
local still = GuiService.ReducedMotionEnabled or script:GetAttribute("Still") == true

local function make(class: string, props: { [string]: any }, parent: Instance): any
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

local function picture(name: string, size: Vector2): EditableImage
	local parts = {}
	while ReplicatedFirst.Art:FindFirstChild(name .. "_" .. #parts + 1) do
		table.insert(parts, ReplicatedFirst.Art[name .. "_" .. #parts + 1].Value)
	end
	local packed = EncodingService:Base64Decode(buffer.fromstring(table.concat(parts)))
	local data = EncodingService:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd)
	local count = size.X * size.Y
	local pixels = buffer.create(count * 4)
	local palette = table.create(256, 0)
	for i = 0, 255 do
		local r, g, b = buffer.readu8(data, i * 3), buffer.readu8(data, i * 3 + 1), buffer.readu8(data, i * 3 + 2)
		palette[i + 1] = 0xFF000000 + b * 65536 + g * 256 + r
	end
	for i = 0, count - 1 do
		buffer.writeu32(pixels, i * 4, palette[buffer.readu8(data, 768 + i) + 1])
	end
	local image = AssetService:CreateEditableImage({ Size = size })
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	return image
end

local gui = make("ScreenGui", { Name = "Mockup", DisplayOrder = 1000, ScreenInsets = Enum.ScreenInsets.None, ResetOnSpawn = false }, Players.LocalPlayer:WaitForChild("PlayerGui"))
local night = make("Frame", { Name = "Night", BackgroundColor3 = NIGHT, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Active = true }, gui)
local screen = make("Frame", { Name = "Screen", BackgroundTransparency = 1, AnchorPoint = MIDDLE, Position = UDim2.fromScale(0.5, 0.5) }, night)
-- Shapes standing in for the pictures if those can't be made. Each has its
-- colour in the dark and its colour once the monitor is on.
local shapes = {}
local writing = {}
local function shape(parent: Instance, x: number, y: number, width: number, height: number, dark: Color3, lit: Color3)
	local frame = make("Frame", { Name = "Shape", BackgroundColor3 = dark, Position = UDim2.fromScale(x, y), Size = UDim2.fromScale(width, height), Visible = false }, parent)
	table.insert(shapes, { frame = frame, dark = dark, lit = lit })
	return frame
end
shape(screen, -5, 1.2, 11, 5, Color3.fromRGB(20, 19, 21), Color3.fromRGB(40, 34, 32))
local function rgb(hex: string): Color3
	return Color3.fromHex(hex)
end
local function round(frame: Frame, radius: number)
	make("UICorner", { CornerRadius = UDim.new(radius, 0) }, frame)
end
round(shape(screen, -0.097, -0.167, 1.194, 1.4, rgb("26282a"), rgb("83857f")), 0.03)
round(shape(screen, -0.022, -0.029, 1.044, 1.058, rgb("1a1c1e"), rgb("a9b2ab")), 0.03)
round(shape(screen, 0, 1.115, 0.032, 0.043, rgb("e0913a"), rgb("ffe9a8")), 0.5)
for i = 0, 3 do
	round(shape(screen, 0.09 + i * 0.056, 1.115, 0.032, 0.043, rgb("1c1e20"), rgb("5c5e5b")), 0.5)
end
round(shape(screen, -0.08, 1.24, 1.08, 0.15, rgb("222426"), rgb("8d8f88")), 0.1)
for row = 0, 2 do
	for i = 0, 11 do
		round(shape(screen, -0.057 + i * 0.087, 1.257 + row * 0.04, 0.075, 0.032, rgb("2b2d30"), rgb("bcbdb4")), 0.15)
	end
end
-- The unpaid letters on one side and the plant on the other.
shape(screen, 1.25, 1.06, 0.3, 0.27, rgb("1e2024"), rgb("5c6066"))
for i = 0, 5 do
	shape(screen, 1.23 + (i % 2) * 0.02, 1.3 - i * 0.05, 0.32, 0.043, rgb("2c2e33"), rgb("8b9097"))
	shape(screen, 1.33 + (i % 2) * 0.02, 1.312 - i * 0.05, 0.09, 0.02, rgb("3c1518"), rgb("9c2a2c"))
end
local function plant(parent: Instance, x: number, y: number, size: number)
	shape(parent, x - 0.08 * size, y, 0.16 * size, 0.045 * size, rgb("4a2418"), rgb("b05a36"))
	shape(parent, x - 0.065 * size, y + 0.045 * size, 0.13 * size, 0.13 * size, rgb("3c1d14"), rgb("964a2c"))
	shape(parent, x - 0.006 * size, y - 0.27 * size, 0.012 * size, 0.27 * size, rgb("14301c"), rgb("3f9a52"))
	for i, leaf in { { -0.1, -0.14 }, { 0, -0.19 }, { -0.09, -0.26 }, { 0, -0.31 } } do
		local frame = shape(parent, x + leaf[1] * size, y + leaf[2] * size, 0.1 * size, 0.05 * size, rgb("183a22"), rgb("4fb364"))
		round(frame, 0.5)
		frame.Rotation = if i % 2 == 1 then 25 else -25
	end
end
plant(screen, 1.1, 1.22, 0.7)
-- Noodle cups, left where they were finished.
for i = 0, 2 do
	shape(screen, -0.56, 0.93 + i * 0.13, 0.22, 0.125, rgb("26282b"), rgb("9a9a94"))
	shape(screen, -0.56, 0.98 + i * 0.13, 0.22, 0.045, rgb("331314"), rgb("7f322b"))
	round(shape(screen, -0.57, 0.92 + i * 0.13, 0.24, 0.025, rgb("33363a"), rgb("b4b4ad")), 0.5)
end
-- Bulb, notes, last notice and clock. Writing shows once the room is lit.
shape(screen, 0.61, -3, 0.006, 2.71, rgb("16181b"), rgb("2c3036"))
round(shape(screen, 0.588, -0.305, 0.05, 0.067, rgb("23272c"), rgb("58616a")), 0.5)
local function sheet(x: number, y: number, width: number, height: number, tilt: number, lit: string, words: string, ink: string, share: number)
	local frame = shape(screen, x, y, width, height, rgb("202226"), rgb(lit))
	frame.Rotation = tilt
	table.insert(writing, make("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromScale(0.1, 0.1), Size = UDim2.fromScale(0.8, share), Font = Enum.Font.GothamMedium, Text = words, TextColor3 = rgb(ink), TextScaled = true, TextTransparency = 1 }, frame))
	return frame
end
sheet(-0.07, -0.33, 0.25, 0.3, -5, "aaa683", "RENT\nLATE", "0b0c10", 0.8)
sheet(0.82, -0.33, 0.25, 0.3, 4, "b89a98", "CALL\nHOME", "0b0c10", 0.8)
local notice = sheet(1.2, 0.18, 0.35, 0.44, 3, "a4a6a4", "FINAL\nNOTICE", "4a0706", 0.5)
for i = 0, 2 do
	shape(notice, 0.15, 0.68 + i * 0.09, 0.7, 0.025, rgb("202226"), rgb("4c4e50"))
end
for i = 0, 1 do
	shape(notice, -0.08 + i * 0.92, -0.02, 0.24, 0.08, rgb("2c2a24"), rgb("5a5344")).Rotation = if i == 0 then -40 else 40
end
local clock = shape(screen, -0.4, 1.08, 0.23, 0.2, rgb("111317"), rgb("1c1f25"))
round(clock, 0.12)
local digits = make("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromScale(0.1, 0.18), Size = UDim2.fromScale(0.8, 0.64), Font = Enum.Font.GothamMedium, Text = "3:47", TextColor3 = rgb("e8953f"), TextScaled = true }, clock)
local pictureProps = { AnchorPoint = MIDDLE, Position = UDim2.fromScale(0.5, 0.5), BackgroundTransparency = 1, ImageTransparency = 1, ResampleMode = Enum.ResamplerMode.Pixelated }
local roomOff = make("ImageLabel", pictureProps, screen)
local roomOn = make("ImageLabel", pictureProps, screen)
roomOff.Size, roomOn.Size = ROOM, ROOM
roomOff.Name, roomOn.Name = "RoomOff", "RoomOn"
-- Rain in the two panes under the blind, placed by their pixels in the picture.
local rain = {}
for pane, x in { 103, 179 } do
	local width = if pane == 1 then 66 else 70
	local frame = make("Frame", { Name = "Pane", BackgroundTransparency = 1, ClipsDescendants = true, ZIndex = 5, Position = UDim2.fromScale(0.5 + (x - 512) / 352, 0.5 + (178 - 448) / 264), Size = UDim2.fromScale(width / 352, 139 / 264) }, screen)
	for i = 1, if still then 4 else 11 do
		table.insert(rain, make("Frame", { BackgroundColor3 = Color3.fromRGB(150, 172, 196), BackgroundTransparency = 1, Rotation = 5, Size = UDim2.new(0, 2, 0.12 + (i % 4) * 0.03, 0), Position = UDim2.fromScale((i * 0.618 + pane * 0.3) % 1, (i * 0.37) % 1) }, frame))
	end
end
local glass = make("Frame", { Name = "Glass", BackgroundColor3 = Color3.fromRGB(5, 7, 10), Size = UDim2.fromScale(1, 1), ClipsDescendants = true }, screen)
local sky = shape(glass, 0, 0, 1, 0.55, Color3.fromRGB(5, 7, 10), WHITE)
make("UIGradient", { Rotation = 90, Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(31, 80, 158)), ColorSequenceKeypoint.new(0.62, Color3.fromRGB(56, 104, 184)), ColorSequenceKeypoint.new(1, Color3.fromRGB(250, 184, 144)) }) }, sky)
shape(glass, 0, 0.53, 1, 0.47, Color3.fromRGB(5, 7, 10), Color3.fromRGB(70, 134, 84))
-- The door stays while travelling, in a pool of light that fades at both sides.
local lawn = {}
for i = 1, 6 do
	local strip = shape(glass, 0.27, 0.635 + i * 0.012, 0.46, if i == 6 then 0.1 else 0.012, NIGHT, NIGHT:Lerp(rgb("2c5435"), i / 6))
	make("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1) }) }, strip)
	lawn[strip] = true
end
local door = {}
for _, part in { { 0.46, 0.522, 0.078, 0.153, "b9a47c" }, { 0.468, 0.535, 0.062, 0.14, "fffcec" }, { 0.53, 0.54, 0.028, 0.14, "f06248" }, { 0.549, 0.605, 0.006, 0.01, "ffd873" } } do
	local frame = shape(glass, part[1], part[2], part[3], part[4], NIGHT, rgb(part[5]))
	door[frame] = true
end
plant(glass, 0.795, 0.52, 0.6)
shape(glass, 0.526, 0, 0.006, 0.31, rgb("05070a"), rgb("20263a"))
round(shape(glass, 0.502, 0.31, 0.054, 0.072, rgb("05070a"), rgb("ffecb8")), 0.5)
local dream = make("ImageLabel", pictureProps, glass)
dream.Name, dream.Size = "Dream", UDim2.fromScale(1, 1)
make("UICorner", { CornerRadius = UDim.new(0.02, 0) }, glass)
make("UICorner", { CornerRadius = UDim.new(0.02, 0) }, dream)
local travel = make("ImageLabel", pictureProps, glass)
travel.Name, travel.Size = "Travel", UDim2.fromScale(1, 1)
local title = make("TextLabel", { Name = "Title", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.09), Size = UDim2.fromScale(0.86, 0.17), FontFace = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Bold), Text = "DIGITAL DREAMS", TextColor3 = WHITE, TextScaled = true, TextTransparency = 1 }, glass)

-- One window holds the loading sign, then Play, in the same place.
local window = make("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 0.965), BackgroundColor3 = CREAM }, glass)
make("UIStroke", { Color = INK, Thickness = 2 }, window)
local bar = make("Frame", { Name = "Bar", BackgroundColor3 = INK, Size = UDim2.new(1, 0, 0, 12) }, window)
for i = 0, 2 do
	make("Frame", { BackgroundColor3 = if i == 0 then AMBER else CREAM, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4 - i * 10, 0.5, 0), Size = UDim2.fromOffset(6, 6) }, bar)
end
local body = make("Frame", { Name = "Body", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 12), Size = UDim2.new(1, 0, 1, -12) }, window)
local status = make("TextLabel", { Name = "Status", BackgroundTransparency = 1, Position = UDim2.fromScale(0, 0.08), Size = UDim2.fromScale(1, 0.48), Font = Enum.Font.Code, TextColor3 = INK, Text = "Logging on" }, body)
local track = make("Frame", { Name = "Track", BackgroundColor3 = INK, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromScale(0.84, 0.24) }, body)
local lane = make("Frame", { Name = "Lane", BackgroundTransparency = 1, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6), ClipsDescendants = true }, track)
local blocks = make("Frame", { Name = "Blocks", BackgroundTransparency = 1, Position = UDim2.fromScale(-1, 0), Size = UDim2.fromScale(0.35, 1) }, lane)
for i = 0, 3 do
	make("Frame", { BackgroundColor3 = AMBER, Position = UDim2.new(i / 4, 1, 0, 0), Size = UDim2.new(1 / 4, -3, 1, 0) }, blocks)
end
local play = make("TextButton", { Name = "Play", AutoButtonColor = false, BackgroundColor3 = AMBER, Position = UDim2.fromOffset(0, 12), Size = UDim2.new(1, 0, 1, -12), FontFace = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Bold), Text = "PLAY", TextColor3 = INK, Visible = false }, window)
local light = make("Frame", { Name = "Light", BackgroundColor3 = Color3.fromRGB(255, 236, 184), Size = UDim2.new(1, 0, 0, 4) }, play)
local shade = make("Frame", { Name = "Shade", BackgroundColor3 = Color3.fromRGB(196, 138, 44), AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 5) }, play)
local push = make("UIPadding", {}, play)
local ring = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Color = WHITE, Thickness = 4, Enabled = false, BorderStrokePosition = Enum.BorderStrokePosition.Inner }, play)
play.SelectionImageObject = make("Frame", { BackgroundTransparency = 1 }, script) -- The ring shows selection instead.

local function layout()
	local view = gui.AbsoluteSize
	local height = math.min(math.max(view.Y * 0.5, math.min(330, view.Y * 0.56)), view.X * 0.74 * 0.75)
	if view.X > view.Y then
		height = math.min(height, view.X * 0.35) -- Keeps the notice whole on a square tablet.
	end
	height = math.round(height / 4) * 4
	screen.Size = UDim2.fromOffset(height * 4 / 3, height)
	local text = math.max(20, math.round(view.Y * 0.027))
	status.TextSize = text
	-- Play stays at least 48 px high on a small screen, where the bar gets thinner.
	local top = if height < 300 then 8 else 12
	window.Size = UDim2.fromOffset(math.max(200, height * 0.62), math.max(48 + top, height * 0.235))
	bar.Size = UDim2.new(1, 0, 0, top)
	body.Position, body.Size = UDim2.fromOffset(0, top), UDim2.new(1, 0, 1, -top)
	play.Position, play.Size = body.Position, body.Size
	play.TextSize = math.max(text * 1.5, (window.Size.Y.Offset - top) * 0.5)
end
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)
layout()
ReplicatedFirst:RemoveDefaultLoadingScreen()
-- Hides chat, health and the player list. The game must turn them back on in a world.
StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)

local function to(object: Instance, seconds: number, goal: { [string]: any })
	local tween = TweenService:Create(object, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), goal)
	tween:Play()
	return tween
end
local sweep = TweenService:Create(blocks, TweenInfo.new(1.8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Position = UDim2.fromScale(0, 0) })
if still then
	-- One block for each step finished, in place of the moving blocks.
	blocks.Position, blocks.Size = UDim2.fromScale(0, 0), UDim2.fromScale(1, 1)
else
	-- A second set follows one track behind, so the track is never empty.
	local second = blocks:Clone()
	second.Position, second.Size = UDim2.fromScale(1 / 0.35, 0), UDim2.fromScale(1, 1)
	second.Parent = blocks
	sweep:Play()
end
RunService.PreRender:Connect(function()
	local now = os.clock()
	for i, drop in rain do
		local clear = 0.4 + (i % 4) * 0.12
		drop.BackgroundTransparency = clear + roomOff.ImageTransparency * (1 - clear)
		if not still then
			drop.Position = UDim2.fromScale(drop.Position.X.Scale, (now * (0.7 + (i % 5) * 0.08) + i * 0.37) % 1.4 - 0.3)
		end
	end
end)

local current = "start"
local hovered, pressed = false, false
local function drawPlay()
	local selected = current == "selected" or hovered or GuiService.SelectedObject == play
	ring.Enabled = selected or pressed
	light.Visible, shade.Visible = not pressed, not pressed
	push.PaddingTop = UDim.new(0, if pressed then 6 else 0)
	play.BackgroundColor3 = if pressed then WHITE elseif selected then INK else AMBER
	play.TextColor3 = if selected and not pressed then WHITE else INK
	ring.Color = if pressed then INK else WHITE
end
local stages = { "start", "room", "loading", "menu", "selected", "travel" }
local function show(stage: string, seconds: number)
	current = stage
	local index = table.find(stages, stage) :: number
	local away = stage == "travel"
	local lit = index >= 3 and not away
	to(roomOff, seconds, { ImageTransparency = if index >= 2 and not away then 0 else 1 })
	to(roomOn, seconds, { ImageTransparency = if lit then 0 else 1 })
	to(dream, seconds, { ImageTransparency = if lit then 0 else 1 })
	to(travel, seconds, { ImageTransparency = if away then 0 else 1 })
	to(title, seconds, { TextTransparency = if lit then 0 else 1 })
	to(glass, seconds, { BackgroundColor3 = if away then NIGHT else Color3.fromRGB(5, 7, 10) })
	play.Visible = stage == "menu" or stage == "selected"
	if stage == "menu" and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = play
	elseif not play.Visible then
		GuiService.SelectedObject = nil
	end
	for _, item in shapes do
		-- What is on the monitor can't be seen until it is on.
		local dreamt = item.frame:IsDescendantOf(glass)
		local seen = if away then door[item.frame] or lawn[item.frame] elseif lit then not lawn[item.frame] else not dreamt
		to(item.frame, seconds, { BackgroundColor3 = if lit or away or dreamt then item.lit else item.dark, BackgroundTransparency = if seen then 0 else 1 })
	end
	for _, label in writing do
		to(label, seconds, { TextTransparency = if lit then 0 else 1 })
	end
	to(digits, seconds, { TextTransparency = if away then 1 else 0 })
	for i, block in blocks:GetChildren() do
		block.Visible = not still or i <= (if away then 2 else index)
	end
	drawPlay()
	status.Text = if away then "Travelling" elseif index < 3 then "Waking up" else "Logging on"
end
show("start", 0)

local began = os.clock()
local arrived, problem = pcall(function()
	assert(not script:GetAttribute("NoArt"), "pictures turned off for a test")
	roomOff.ImageContent = Content.fromObject(picture("room_off", Vector2.new(1024, 896)))
	task.wait()
	roomOn.ImageContent = Content.fromObject(picture("room_on", Vector2.new(1024, 896)))
	task.wait()
	dream.ImageContent = Content.fromObject(picture("dream", Vector2.new(352, 264)))
	task.wait()
	travel.ImageContent = Content.fromObject(picture("travel", Vector2.new(352, 264)))
end)
if not arrived then
	warn("Showing plain shapes, because the pictures could not be made: " .. tostring(problem))
	for _, picture in { roomOff, roomOn, dream, travel } do
		picture.Visible = false
	end
	for _, item in shapes do
		item.frame.Visible = true
	end
	for _, drop in rain do
		drop.Visible = false
	end
end
gui:SetAttribute("DecodeSeconds", os.clock() - began)

local function press()
	if current ~= "menu" and current ~= "selected" then
		return
	end
	hovered, pressed = false, false
	show("travel", 0.8)
	task.wait(3)
	if current == "travel" then
		show("menu", 0.8)
	end
end
play.Activated:Connect(press)
play.MouseEnter:Connect(function()
	hovered = UserInputService.PreferredInput == Enum.PreferredInput.KeyboardAndMouse
	drawPlay()
end)
play.MouseLeave:Connect(function()
	hovered, pressed = false, false
	drawPlay()
end)
play.InputBegan:Connect(function(input: InputObject)
	local kind = input.UserInputType
	if kind == Enum.UserInputType.MouseButton1 or kind == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.ButtonA then
		pressed = true
		drawPlay()
	end
end)
play.InputEnded:Connect(function()
	pressed = false
	drawPlay()
end)
GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(drawPlay)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(function()
	local gamepad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	GuiService.SelectedObject = if gamepad and play.Visible then play else nil
end)
local keys = make("InputContext", { Name = "Keys" }, gui)
local enter = make("InputAction", { Name = "Enter", Type = Enum.InputActionType.Bool }, keys)
for _, key in { Enum.KeyCode.Return, Enum.KeyCode.Space, Enum.KeyCode.ButtonA } do
	make("InputBinding", { KeyCode = key }, enter)
end
enter.Pressed:Connect(function()
	pressed = play.Visible
	drawPlay()
end)
enter.Released:Connect(function()
	if pressed then
		press()
	end
end)

gui:GetAttributeChangedSignal("Stage"):Connect(function()
	show(gui:GetAttribute("Stage"), 0)
end)
for _, step in { { "room", 0.8, 1 }, { "loading", 1.6, 3 }, { "menu", 0.4, 0 } } do
	if gui:GetAttribute("Stage") then
		return
	end
	show(step[1] :: string, step[2] :: number)
	task.wait((step[2] :: number) + (step[3] :: number))
end
