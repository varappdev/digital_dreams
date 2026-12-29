--!strict
-- Covers the screen until the game has loaded and the server has released the
-- character. Uses plain instances because React has not replicated yet.

local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

-- Stops the screen from flashing by on fast connections.
local MINIMUM_SECONDS = 2
local FADE_SECONDS = 0.6

local BACKGROUND = Color3.fromRGB(9, 8, 20)
local TRACK = Color3.fromRGB(38, 34, 66)
local ACCENT = Color3.fromRGB(150, 120, 255)
local TEXT = Color3.fromRGB(235, 232, 255)

local startedAt = os.clock()
local player = Players.LocalPlayer

local screen = Instance.new("ScreenGui")
screen.Name = "LoadingScreen"
screen.DisplayOrder = 1000
screen.ScreenInsets = Enum.ScreenInsets.None
screen.ResetOnSpawn = false

local cover = Instance.new("CanvasGroup")
cover.Name = "Cover"
cover.Active = true
cover.BackgroundColor3 = BACKGROUND
cover.BorderSizePixel = 0
cover.Size = UDim2.fromScale(1, 1)
cover.Parent = screen

local title = Instance.new("TextLabel")
title.Name = "Title"
title.AnchorPoint = Vector2.new(0.5, 1)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Code
title.Position = UDim2.new(0.5, 0, 0.5, -12)
title.Size = UDim2.new(0.8, 0, 0, 48)
title.Text = "DIGITAL DREAMS"
title.TextColor3 = TEXT
title.TextScaled = true
title.Parent = cover

local track = Instance.new("Frame")
track.Name = "Track"
track.AnchorPoint = Vector2.new(0.5, 0)
track.BackgroundColor3 = TRACK
track.BorderSizePixel = 0
track.ClipsDescendants = true
track.Position = UDim2.new(0.5, 0, 0.5, 12)
track.Size = UDim2.fromOffset(240, 4)
track.Parent = cover

local bar = Instance.new("Frame")
bar.Name = "Bar"
bar.BackgroundColor3 = ACCENT
bar.BorderSizePixel = 0
bar.Position = UDim2.fromScale(-0.35, 0)
bar.Size = UDim2.fromScale(0.35, 1)
bar.Parent = track

screen.Parent = player:WaitForChild("PlayerGui")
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
-- The server can only release a character that exists.
if not player.Character then
	player.CharacterAdded:Wait()
end
task.wait(MINIMUM_SECONDS - (os.clock() - startedAt))

local loadingFinished = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("LoadingFinished") :: RemoteEvent
loadingFinished:FireServer()
while not player:GetAttribute("Loaded") do
	player:GetAttributeChangedSignal("Loaded"):Wait()
end

local fade = TweenService:Create(cover, TweenInfo.new(FADE_SECONDS), { GroupTransparency = 1 })
fade:Play()
fade.Completed:Wait()
sweep:Cancel()
screen:Destroy()
