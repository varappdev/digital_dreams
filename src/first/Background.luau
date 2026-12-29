--!strict
-- The one background behind both the loading screen and the main menu. The
-- loading screen shows it, and the main menu removes it once the player is in a world.

local Players = game:GetService("Players")

local Theme = require(script.Parent:WaitForChild("Theme") :: ModuleScript) :: any

local screen = Instance.new("ScreenGui")
screen.Name = "Background"
screen.DisplayOrder = 900
screen.ScreenInsets = Enum.ScreenInsets.None
screen.ResetOnSpawn = false

local cover = Instance.new("Frame")
cover.Name = "Cover"
cover.Active = true
cover.BackgroundColor3 = Theme.Background
cover.BorderSizePixel = 0
cover.Size = UDim2.fromScale(1, 1)
cover.Parent = screen

local Background = {}

function Background.show()
	screen.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

function Background.hide()
	screen:Destroy()
end

return Background
