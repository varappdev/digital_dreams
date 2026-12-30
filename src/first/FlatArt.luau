--!strict
-- Draws the room and the dream from plain shapes, for when the pictures can't
-- be made. Every shape starts see-through and knows its colour in the dark and
-- its colour once the monitor is on.

local Theme = require(script.Parent:WaitForChild("Theme") :: ModuleScript) :: any
local make = require(script.Parent:WaitForChild("make") :: ModuleScript) :: any

-- "room" is around the monitor and "dream" is on it. While travelling, only the
-- "door" and the "lawn" under it are left.
export type Place = "room" | "dream" | "door" | "lawn"
export type Shape = { frame: Frame, place: Place, dark: Color3, lit: Color3 }
-- Writing on paper shows once the room is lit. The clock's digits glow in the dark.
export type Writing = { label: TextLabel, glows: boolean }

local PLANT_LEAVES = { { -0.1, -0.14 }, { 0, -0.19 }, { -0.09, -0.26 }, { 0, -0.31 } }

local function round(frame: Frame, radius: number)
	make("UICorner", { CornerRadius = UDim.new(radius, 0) }, frame)
end

-- Positions and sizes are shares of the monitor's glass, which `room` and
-- `glass` both match.
return function(room: Frame, glass: Frame): ({ Shape }, { Writing })
	local shapes: { Shape } = {}
	local writing: { Writing } = {}

	local function shape(parent: Instance, place: Place, x: number, y: number, width: number, height: number, dark: string, lit: string): Frame
		local frame = make("Frame", {
			BackgroundColor3 = Color3.fromHex(dark),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(x, y),
			Size = UDim2.fromScale(width, height),
		}, parent)
		table.insert(shapes, { frame = frame, place = place, dark = Color3.fromHex(dark), lit = Color3.fromHex(lit) })
		return frame
	end

	local function write(paper: Frame, position: UDim2, size: UDim2, text: string, color: string, glows: boolean)
		local label = make("TextLabel", {
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Position = position,
			Size = size,
			Text = text,
			TextColor3 = Color3.fromHex(color),
			TextScaled = true,
			TextTransparency = 1,
		}, paper)
		table.insert(writing, { label = label, glows = glows })
	end

	local function plant(parent: Instance, place: Place, x: number, y: number, size: number)
		shape(parent, place, x - 0.08 * size, y, 0.16 * size, 0.045 * size, "4a2418", "b05a36")
		shape(parent, place, x - 0.065 * size, y + 0.045 * size, 0.13 * size, 0.13 * size, "3c1d14", "964a2c")
		shape(parent, place, x - 0.006 * size, y - 0.27 * size, 0.012 * size, 0.27 * size, "14301c", "3f9a52")
		for i, leaf in PLANT_LEAVES do
			local frame = shape(parent, place, x + leaf[1] * size, y + leaf[2] * size, 0.1 * size, 0.05 * size, "183a22", "4fb364")
			round(frame, 0.5)
			frame.Rotation = if i % 2 == 1 then 25 else -25
		end
	end

	-- The desk, and the monitor with its lights and keyboard.
	shape(room, "room", -5, 1.2, 11, 5, "141315", "282220")
	round(shape(room, "room", -0.097, -0.167, 1.194, 1.4, "26282a", "83857f"), 0.03)
	round(shape(room, "room", -0.022, -0.029, 1.044, 1.058, "1a1c1e", "a9b2ab"), 0.03)
	round(shape(room, "room", 0, 1.115, 0.032, 0.043, "e0913a", "ffe9a8"), 0.5)
	for i = 0, 3 do
		round(shape(room, "room", 0.09 + i * 0.056, 1.115, 0.032, 0.043, "1c1e20", "5c5e5b"), 0.5)
	end
	round(shape(room, "room", -0.08, 1.24, 1.08, 0.15, "222426", "8d8f88"), 0.1)
	for row = 0, 2 do
		for i = 0, 11 do
			round(shape(room, "room", -0.057 + i * 0.087, 1.257 + row * 0.04, 0.075, 0.032, "2b2d30", "bcbdb4"), 0.15)
		end
	end

	-- The unpaid letters, the plant, and noodle cups left where they were finished.
	shape(room, "room", 1.25, 1.06, 0.3, 0.27, "1e2024", "5c6066")
	for i = 0, 5 do
		shape(room, "room", 1.23 + (i % 2) * 0.02, 1.3 - i * 0.05, 0.32, 0.043, "2c2e33", "8b9097")
		shape(room, "room", 1.33 + (i % 2) * 0.02, 1.312 - i * 0.05, 0.09, 0.02, "3c1518", "9c2a2c")
	end
	plant(room, "room", 1.1, 1.22, 0.7)
	for i = 0, 2 do
		shape(room, "room", -0.56, 0.93 + i * 0.13, 0.22, 0.125, "26282b", "9a9a94")
		shape(room, "room", -0.56, 0.98 + i * 0.13, 0.22, 0.045, "331314", "7f322b")
		round(shape(room, "room", -0.57, 0.92 + i * 0.13, 0.24, 0.025, "33363a", "b4b4ad"), 0.5)
	end

	-- The bulb, the notes, the last notice and the clock.
	shape(room, "room", 0.61, -3, 0.006, 2.71, "16181b", "2c3036")
	round(shape(room, "room", 0.588, -0.305, 0.05, 0.067, "23272c", "58616a"), 0.5)
	local function sheet(x: number, y: number, width: number, height: number, tilt: number, lit: string, text: string, ink: string, share: number): Frame
		local paper = shape(room, "room", x, y, width, height, "202226", lit)
		paper.Rotation = tilt
		write(paper, UDim2.fromScale(0.1, 0.1), UDim2.fromScale(0.8, share), text, ink, false)
		return paper
	end
	sheet(-0.07, -0.33, 0.25, 0.3, -5, "aaa683", "RENT\nLATE", "0b0c10", 0.8)
	sheet(0.82, -0.33, 0.25, 0.3, 4, "b89a98", "CALL\nHOME", "0b0c10", 0.8)
	local notice = sheet(1.2, 0.18, 0.35, 0.44, 3, "a4a6a4", "FINAL\nNOTICE", "4a0706", 0.5)
	for i = 0, 2 do
		shape(notice, "room", 0.15, 0.68 + i * 0.09, 0.7, 0.025, "202226", "4c4e50")
	end
	shape(notice, "room", -0.08, -0.02, 0.24, 0.08, "2c2a24", "5a5344").Rotation = -40
	shape(notice, "room", 0.84, -0.02, 0.24, 0.08, "2c2a24", "5a5344").Rotation = 40
	local clock = shape(room, "room", -0.4, 1.08, 0.23, 0.2, "111317", "1c1f25")
	round(clock, 0.12)
	write(clock, UDim2.fromScale(0.1, 0.18), UDim2.fromScale(0.8, 0.64), "3:47", "e8953f", true)

	-- The dream's sky, field, door, plant and bulb.
	local sky = shape(glass, "dream", 0, 0, 1, 0.55, "05070a", "ffffff")
	make("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(31, 80, 158)),
			ColorSequenceKeypoint.new(0.62, Color3.fromRGB(56, 104, 184)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(250, 184, 144)),
		}),
		Rotation = 90,
	}, sky)
	shape(glass, "dream", 0, 0.53, 1, 0.47, "05070a", "468654")
	local night = Theme.Night :: Color3
	for i = 1, 6 do
		local green = night:Lerp(Color3.fromHex("2c5435"), i / 6)
		local strip = shape(glass, "lawn", 0.27, 0.635 + i * 0.012, 0.46, if i == 6 then 0.1 else 0.012, night:ToHex(), green:ToHex())
		make("UIGradient", {
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.5, 0),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, strip)
	end
	shape(glass, "door", 0.46, 0.522, 0.078, 0.153, night:ToHex(), "b9a47c")
	shape(glass, "door", 0.468, 0.535, 0.062, 0.14, night:ToHex(), "fffcec")
	shape(glass, "door", 0.53, 0.54, 0.028, 0.14, night:ToHex(), "f06248")
	shape(glass, "door", 0.549, 0.605, 0.006, 0.01, night:ToHex(), "ffd873")
	plant(glass, "dream", 0.795, 0.52, 0.6)
	shape(glass, "dream", 0.526, 0, 0.006, 0.31, "05070a", "20263a")
	round(shape(glass, "dream", 0.502, 0.31, 0.054, 0.072, "05070a", "ffecb8"), 0.5)

	return shapes, writing
end
