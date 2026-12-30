--!strict
-- The loading screen, main menu and travel screen: a dark room where a monitor
-- switches on to a dream, and the dream's door, which is all that is left while
-- travelling. One window on the monitor holds the loading sign, then Play, then
-- the travel sign, so nothing moves as one screen becomes the next.
--
-- Uses plain instances because it runs before `Packages` has replicated.

local AssetService = game:GetService("AssetService")
local EncodingService = game:GetService("EncodingService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local First = script.Parent :: Instance
local FlatArt = require(First:WaitForChild("FlatArt") :: ModuleScript) :: any
local Theme = require(First:WaitForChild("Theme") :: ModuleScript) :: any
local make = require(First:WaitForChild("make") :: ModuleScript) :: any
local Art = First:WaitForChild("Art")

type Stage = "dark" | "room" | "lit" | "travel" | "world"

local ROOM_SECONDS = 0.8
-- Any faster and the monitor would flash.
local BRIGHTEN_SECONDS = 1.6
local PLAY_FADE_SECONDS = 0.4
local LEAVE_MENU_SECONDS = 0.8
local TRAVEL_FADE_SECONDS = 0.5

local MIDDLE = Vector2.new(0.5, 0.5)
local FULL = UDim2.fromScale(1, 1)
local ROOM_PIXELS = Vector2.new(1024, 896)
local GLASS_PIXELS = Vector2.new(352, 264)
local BOLD_CODE = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Bold)

local STATUS: { [Stage]: string } = { dark = "Waking up", room = "Waking up", lit = "Logging on", travel = "Travelling" }
-- Under Reduced Motion the bar fills a block at a time instead of moving.
local STILL_BLOCKS: { [Stage]: number } = { dark = 1, room = 2, lit = 3, travel = 2 }

local still = GuiService.ReducedMotionEnabled
local stage: Stage = "dark"
local hovered, pressed = false, false
local onPlay: (() -> ())? = nil
local shapes: { any } = {}
local writing: { any } = {}
local roomImages: { EditableImage } = {}

local gui = make("ScreenGui", {
	Name = "Scene",
	DisplayOrder = 1000,
	ResetOnSpawn = false,
	ScreenInsets = Enum.ScreenInsets.None,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
local night = make("Frame", { Name = "Night", Active = true, BackgroundColor3 = Theme.Night, ClipsDescendants = true, Size = FULL }, gui)
-- Everything is sized from the monitor's glass, which this matches.
local monitor = make("Frame", { Name = "Monitor", AnchorPoint = MIDDLE, BackgroundTransparency = 1, Position = UDim2.fromScale(0.5, 0.5) }, night)

local function picture(name: string, size: UDim2, parent: Instance): ImageLabel
	return make("ImageLabel", {
		Name = name,
		AnchorPoint = MIDDLE,
		BackgroundTransparency = 1,
		ImageTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		ResampleMode = Enum.ResamplerMode.Pixelated,
		Size = size,
	}, parent)
end

local roomShapes = make("Frame", { Name = "RoomShapes", BackgroundTransparency = 1, Size = FULL }, monitor)
local ROOM_SIZE = UDim2.fromScale(ROOM_PIXELS.X / GLASS_PIXELS.X, ROOM_PIXELS.Y / GLASS_PIXELS.Y)
local roomOff = picture("RoomOff", ROOM_SIZE, monitor)
local roomOn = picture("RoomOn", ROOM_SIZE, monitor)

-- Rain in the room's two window panes, placed by their pixels in the picture.
local rain: { Frame } = {}
for pane, area in { Rect.new(103, 178, 169, 317), Rect.new(179, 178, 249, 317) } do
	local corner = (area.Min - ROOM_PIXELS / 2) / GLASS_PIXELS + MIDDLE
	local frame = make("Frame", {
		Name = "Pane",
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.fromScale(corner.X, corner.Y),
		Size = UDim2.fromScale(area.Width / GLASS_PIXELS.X, area.Height / GLASS_PIXELS.Y),
	}, monitor)
	for i = 1, if still then 4 else 11 do
		local drop: Frame = make("Frame", {
			Name = "Drop",
			BackgroundColor3 = Theme.Rain,
			BackgroundTransparency = 1,
			Position = UDim2.fromScale((i * 0.618 + pane * 0.3) % 1, (i * 0.37) % 1),
			Rotation = 5,
			Size = UDim2.new(0, 2, 0.12 + (i % 4) * 0.03, 0),
		}, frame)
		table.insert(rain, drop)
	end
end

local glass = make("Frame", { Name = "Glass", BackgroundColor3 = Theme.Glass, ClipsDescendants = true, Size = FULL }, monitor)
local dreamShapes = make("Frame", { Name = "DreamShapes", BackgroundTransparency = 1, Size = FULL }, glass)
local dream = picture("Dream", FULL, glass)
local travel = picture("Travel", FULL, glass)
make("UICorner", { CornerRadius = UDim.new(0.02, 0) }, glass)
make("UICorner", { CornerRadius = UDim.new(0.02, 0) }, dream)
local title = make("TextLabel", {
	Name = "Title",
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundTransparency = 1,
	FontFace = BOLD_CODE,
	Position = UDim2.fromScale(0.5, 0.09),
	Size = UDim2.fromScale(0.86, 0.17),
	Text = "DIGITAL DREAMS",
	TextColor3 = Theme.White,
	TextScaled = true,
	TextTransparency = 1,
}, glass)

local window = make("Frame", { Name = "Window", AnchorPoint = Vector2.new(0.5, 1), BackgroundColor3 = Theme.Cream, Position = UDim2.fromScale(0.5, 0.965) }, glass)
make("UIStroke", { Color = Theme.Ink, Thickness = 2 }, window)
local bar = make("Frame", { Name = "Bar", BackgroundColor3 = Theme.Ink }, window)
for i = 0, 2 do
	make("Frame", {
		Name = "Button",
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = if i == 0 then Theme.Amber else Theme.Cream,
		Position = UDim2.new(1, -4 - i * 10, 0.5, 0),
		Size = UDim2.fromOffset(6, 6),
	}, bar)
end

local sign = make("Frame", { Name = "Sign", BackgroundTransparency = 1 }, window)
local status = make("TextLabel", {
	Name = "Status",
	BackgroundTransparency = 1,
	Font = Enum.Font.Code,
	Position = UDim2.fromScale(0, 0.08),
	Size = UDim2.fromScale(1, 0.48),
	Text = STATUS.dark,
	TextColor3 = Theme.Ink,
}, sign)
local track = make("Frame", { Name = "Track", AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Theme.Ink, Position = UDim2.fromScale(0.5, 0.62), Size = UDim2.fromScale(0.84, 0.24) }, sign)
local lane = make("Frame", { Name = "Lane", BackgroundTransparency = 1, ClipsDescendants = true, Position = UDim2.fromOffset(3, 3), Size = UDim2.new(1, -6, 1, -6) }, track)

local function addBlocks(position: UDim2, size: UDim2, parent: Instance): Frame
	local blocks = make("Frame", { Name = "Blocks", BackgroundTransparency = 1, Position = position, Size = size }, parent)
	for i = 0, 3 do
		make("Frame", { Name = "Block", BackgroundColor3 = Theme.Amber, Position = UDim2.new(i / 4, 1, 0, 0), Size = UDim2.new(1 / 4, -3, 1, 0) }, blocks)
	end
	return blocks
end
local blocks: Frame
if still then
	blocks = addBlocks(UDim2.new(), FULL, lane)
else
	blocks = addBlocks(UDim2.fromScale(-1, 0), UDim2.fromScale(0.35, 1), lane)
	-- A second set follows one track behind, so the track is never empty.
	addBlocks(UDim2.fromScale(1 / 0.35, 0), FULL, blocks)
end
local sweep = TweenService:Create(blocks, TweenInfo.new(1.8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), { Position = UDim2.new() })

-- What stays solid until the player is in a world, and the property that fades it.
local solids: { [Instance]: string } = { [night] = "BackgroundTransparency", [glass] = "BackgroundTransparency", [window] = "BackgroundTransparency" }
for _, object in window:GetDescendants() do
	if object:IsA("UIStroke") then
		solids[object] = "Transparency"
	elseif object:IsA("TextLabel") then
		solids[object] = "TextTransparency"
	elseif object.BackgroundTransparency == 0 then
		solids[object] = "BackgroundTransparency"
	end
end

local play = make("TextButton", { Name = "Play", AutoButtonColor = false, BackgroundTransparency = 1, FontFace = BOLD_CODE, Text = "PLAY", TextTransparency = 1, Visible = false }, window)
local light = make("Frame", { Name = "Light", BackgroundColor3 = Theme.AmberLight, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 4) }, play)
local shade = make("Frame", { Name = "Shade", AnchorPoint = Vector2.new(0, 1), BackgroundColor3 = Theme.AmberShade, BackgroundTransparency = 1, Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 5) }, play)
local push = make("UIPadding", {}, play)
local ring = make("UIStroke", { ApplyStrokeMode = Enum.ApplyStrokeMode.Border, BorderStrokePosition = Enum.BorderStrokePosition.Inner, Thickness = 4 }, play)
play.SelectionImageObject = make("Frame", { BackgroundTransparency = 1 }) -- The ring shows selection instead.

local keys = make("InputContext", { Name = "Keys", Enabled = false }, gui)
local enter = make("InputAction", { Name = "Enter", Type = Enum.InputActionType.Bool }, keys)
for _, key in { Enum.KeyCode.Return, Enum.KeyCode.Space, Enum.KeyCode.ButtonA } do
	make("InputBinding", { KeyCode = key }, enter)
end

local function layout()
	local view = gui.AbsoluteSize
	local height = math.min(math.max(view.Y * 0.5, math.min(330, view.Y * 0.56)), view.X * 0.74 * 0.75)
	if view.X > view.Y then
		height = math.min(height, view.X * 0.35) -- Keeps the notice whole on a square tablet.
	end
	height = math.round(height / 4) * 4
	monitor.Size = UDim2.fromOffset(height * 4 / 3, height)

	-- Play stays at least 48 px high on a small screen, where the bar gets thinner.
	local top = if height < 300 then 8 else 12
	local windowHeight = math.max(48 + top, height * 0.235)
	window.Size = UDim2.fromOffset(math.max(200, height * 0.62), windowHeight)
	bar.Size = UDim2.new(1, 0, 0, top)
	sign.Position, sign.Size = UDim2.fromOffset(0, top), UDim2.new(1, 0, 1, -top)
	play.Position, play.Size = sign.Position, sign.Size
	status.TextSize = math.max(20, math.round(view.Y * 0.027))
	play.TextSize = math.max(status.TextSize * 1.5, (windowHeight - top) * 0.5)
end

local function drawPlay()
	local selected = hovered or GuiService.SelectedObject == play
	ring.Enabled = selected or pressed
	ring.Color = if pressed then Theme.Ink else Theme.White
	light.Visible, shade.Visible = not pressed, not pressed
	push.PaddingTop = UDim.new(0, if pressed then 6 else 0)
	play.BackgroundColor3 = if pressed then Theme.White elseif selected then Theme.Ink else Theme.Amber
	play.TextColor3 = if selected and not pressed then Theme.White else Theme.Ink
end

local function setPlayOffered(offered: boolean)
	play.Visible = offered
	sign.Visible = not offered
	keys.Enabled = offered
	hovered, pressed = false, false
	drawPlay()
end

-- Gamepads need something selected before they can press anything.
local function updateSelection()
	if play.Visible and UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = play
	elseif GuiService.SelectedObject == play then
		GuiService.SelectedObject = nil
	end
end

local function shapeShows(place: string): boolean
	if stage == "travel" then
		return place == "door" or place == "lawn"
	end
	return (stage == "lit" and place ~= "lawn") or (stage == "room" and place == "room")
end

-- Fades everything to how it looks in a stage. Returns a tween that ends with the rest.
local function show(nextStage: Stage, seconds: number): Tween
	stage = nextStage
	local lit, away, gone = stage == "lit", stage == "travel", stage == "world"
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
	local function fade(object: Instance, property: string, visible: boolean): Tween
		local tween = TweenService:Create(object, info, { [property] = if visible then 0 else 1 })
		tween:Play()
		return tween
	end

	fade(roomOff, "ImageTransparency", stage == "room" or lit)
	fade(roomOn, "ImageTransparency", lit)
	fade(dream, "ImageTransparency", lit)
	fade(travel, "ImageTransparency", away)
	fade(title, "TextTransparency", lit)
	TweenService:Create(glass, info, { BackgroundColor3 = if away or gone then Theme.Night else Theme.Glass }):Play()
	for _, shape in shapes do
		fade(shape.frame, "BackgroundTransparency", shapeShows(shape.place))
		TweenService:Create(shape.frame, info, { BackgroundColor3 = if lit or away then shape.lit else shape.dark }):Play()
	end
	for _, words in writing do
		fade(words.label, "TextTransparency", lit or (words.glows and stage == "room"))
	end
	for object, property in solids do
		if object ~= night then
			fade(object, property, not gone)
		end
	end

	if not gone then
		status.Text = STATUS[stage]
		if still then
			for i, block in blocks:GetChildren() do
				(block :: Frame).Visible = i <= STILL_BLOCKS[stage]
			end
		end
	end
	return fade(night, "BackgroundTransparency", not gone)
end

local function press()
	if not onPlay or not play.Visible then
		return
	end
	setPlayOffered(false)
	updateSelection()
	show("travel", LEAVE_MENU_SECONDS)
	onPlay()
end

local function createImage(name: string, parts: number, size: Vector2): EditableImage
	local text = table.create(parts)
	for i = 1, parts do
		text[i] = (Art:WaitForChild(`{name}_{i}`) :: StringValue).Value
	end
	local packed = EncodingService:Base64Decode(buffer.fromstring(table.concat(text)))
	local pixels = EncodingService:DecompressBuffer(packed, Enum.CompressionAlgorithm.Zstd)
	-- Nil if the device has no memory left for it.
	local image = assert(AssetService:CreateEditableImage({ Size = size }), "no memory left for pictures")
	image:WritePixelsBuffer(Vector2.zero, size, pixels)
	return image
end

local rainfall = RunService.PreRender:Connect(function()
	local now = os.clock()
	for i, drop in rain do
		local clear = 0.4 + (i % 4) * 0.12
		drop.BackgroundTransparency = clear + roomOff.ImageTransparency * (1 - clear)
		if not still then
			drop.Position = UDim2.fromScale(drop.Position.X.Scale, (now * (0.7 + (i % 5) * 0.08) + i * 0.37) % 1.4 - 0.3)
		end
	end
end)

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
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		pressed = true
		drawPlay()
	end
end)
play.InputEnded:Connect(function()
	pressed = false
	drawPlay()
end)
enter.Pressed:Connect(function()
	pressed = true
	drawPlay()
end)
enter.Released:Connect(function()
	if pressed then
		press()
	end
end)
GuiService:GetPropertyChangedSignal("SelectedObject"):Connect(drawPlay)
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(updateSelection)
gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

local Scene = {}

-- Shows the dark monitor and its loading sign.
function Scene.open()
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	layout()
	if not still then
		sweep:Play()
	end
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
end

-- Makes the pictures, or draws the flat version if the game or device can't.
function Scene.loadPictures()
	local made, problem = pcall(function()
		local off = createImage("room_off", 2, ROOM_PIXELS)
		local on = createImage("room_on", 1, ROOM_PIXELS)
		local dreamImage = createImage("dream", 1, GLASS_PIXELS)
		roomImages = { off, on, dreamImage }
		travel.ImageContent = Content.fromObject(createImage("travel", 1, GLASS_PIXELS))
		roomOff.ImageContent = Content.fromObject(off)
		roomOn.ImageContent = Content.fromObject(on)
		dream.ImageContent = Content.fromObject(dreamImage)
	end)
	if not made then
		warn(`Showing plain shapes, because the pictures could not be made: {problem}`)
		for _, label in { roomOff, roomOn, dream, travel } do
			label.Visible = false
		end
		for _, drop in rain do
			drop.Visible = false
		end
		shapes, writing = FlatArt(roomShapes, dreamShapes)
	end
end

-- Fades the room in, then switches the monitor on. Yields until the monitor
-- starts to brighten.
function Scene.wake()
	show("room", ROOM_SECONDS)
	task.wait(ROOM_SECONDS)
	show("lit", BRIGHTEN_SECONDS)
end

-- Fades Play in where the loading sign was. It can be pressed from the first frame.
-- Yields for a frame, because Roblox refuses to select a button not yet drawn.
function Scene.offerPlay(callback: () -> ())
	onPlay = callback
	setPlayOffered(true)
	local info = TweenInfo.new(PLAY_FADE_SECONDS)
	TweenService:Create(play, info, { BackgroundTransparency = 0, TextTransparency = 0 }):Play()
	for _, edge in { light, shade } do
		TweenService:Create(edge, info, { BackgroundTransparency = 0 }):Play()
	end
	RunService.PreRender:Wait()
	task.wait()
	updateSelection()
end

-- Yields until the screen hides the world. Pressing Play has hidden it already.
function Scene.cover()
	if stage == "travel" then
		return
	end
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	gui.Enabled = true
	night.Active = true
	if not still then
		sweep:Play()
	end
	show("travel", TRAVEL_FADE_SECONDS).Completed:Wait()
end

-- Yields until the player can see the world.
function Scene.uncover()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
	night.Active = false
	show("world", TRAVEL_FADE_SECONDS).Completed:Wait()
	gui.Enabled = false
	sweep:Cancel()

	-- Players don't come back to the room, so free its memory.
	rainfall:Disconnect()
	for _, image in roomImages do
		image:Destroy()
	end
	roomImages = {}
end

return Scene
