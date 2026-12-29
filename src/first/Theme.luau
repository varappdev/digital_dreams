--!strict
-- The look shared by the loading screen and the main menu.

return {
	Background = Color3.fromRGB(9, 8, 20),
	Track = Color3.fromRGB(38, 34, 66),
	Accent = Color3.fromRGB(150, 120, 255),
	Text = Color3.fromRGB(235, 232, 255),
	Font = Enum.Font.Code,

	-- TextLabel properties. Both screens draw the title from these, so it stays
	-- put as one fades into the other.
	Title = {
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		Font = Enum.Font.Code,
		Position = UDim2.new(0.5, 0, 0.5, -12),
		Size = UDim2.new(0.8, 0, 0, 48),
		Text = "DIGITAL DREAMS",
		TextColor3 = Color3.fromRGB(235, 232, 255),
		TextScaled = true,
	} :: { [string]: any },
}
