--!strict
-- Covers the screen until the main menu is ready underneath. Uses plain
-- instances because React has not replicated yet.

local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local TweenService = game:GetService("TweenService")

local Background = require(script.Parent:WaitForChild("Background") :: ModuleScript) :: any
local Theme = require(script.Parent:WaitForChild("Theme") :: ModuleScript) :: any

-- Stops the screen from flashing by on fast connections.
local MINIMUM_SECONDS = 2
local FADE_SECONDS = 0.6

local startedAt = os.clock()
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local screen = Instance.new("ScreenGui")
screen.Name = "LoadingScreen"
screen.DisplayOrder = 1000
screen.ScreenInsets = Enum.ScreenInsets.None
screen.ResetOnSpawn = false

local content = Instance.new("CanvasGroup")
content.Name = "Content"
content.Active = true
content.BackgroundTransparency = 1
content.Size = UDim2.fromScale(1, 1)
content.Parent = screen

local title = Instance.new("TextLabel")
title.Name = "Title"
for property, value in Theme.Title do
	(title :: any)[property] = value
end
title.Parent = content

local track = Instance.new("Frame")
track.Name = "Track"
track.AnchorPoint = Vector2.new(0.5, 0)
track.BackgroundColor3 = Theme.Track
track.BorderSizePixel = 0
track.ClipsDescendants = true
track.Position = UDim2.new(0.5, 0, 0.5, 12)
track.Size = UDim2.fromOffset(240, 4)
track.Parent = content

local bar = Instance.new("Frame")
bar.Name = "Bar"
bar.BackgroundColor3 = Theme.Accent
bar.BorderSizePixel = 0
bar.Position = UDim2.fromScale(-0.35, 0)
bar.Size = UDim2.fromScale(0.35, 1)
bar.Parent = track

Background.show()
screen.Parent = playerGui
ReplicatedFirst:RemoveDefaultLoadingScreen()

local sweep = TweenService:Create(
	bar,
	TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1),
	{ Position = UDim2.fromScale(1, 0) }
)
sweep:Play()

if not game:IsLoaded() then
	game.Loaded:Wait()
end
playerGui:WaitForChild("MainMenu", math.huge)
task.wait(MINIMUM_SECONDS - (os.clock() - startedAt))

local fade = TweenService:Create(content, TweenInfo.new(FADE_SECONDS), { GroupTransparency = 1 })
fade:Play()
fade.Completed:Wait()
sweep:Cancel()
screen:Destroy()
