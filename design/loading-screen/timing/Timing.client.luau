--!strict
-- Prints the milliseconds from joining to each step a player can see. Works on
-- any version of the screens, because it looks only for a button saying PLAY.
-- Server and client share a clock only in Studio, so the figures mean nothing elsewhere.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local joinedAt: number? = nil
local seen: { [string]: number } = {}

local function mark(step: string)
	if not seen[step] then
		seen[step] = DateTime.now().UnixTimestampMillis
	end
end

local function playWorks(): boolean
	for _, object in playerGui:GetDescendants() do
		if object:IsA("TextButton") and object.Text == "PLAY" and object.Visible and object.Active then
			return true
		end
	end
	return false
end

mark("script runs")
game.Loaded:Once(function()
	mark("game loaded")
end)
player:GetAttributeChangedSignal("World"):Once(function()
	mark("in a world")
end)
local watch: RBXScriptConnection
watch = RunService.PreRender:Connect(function()
	if playerGui:FindFirstChildWhichIsA("ScreenGui") then
		mark("first screen")
	end
	if playWorks() then
		mark("Play works")
		watch:Disconnect()
	end
end)

while not (joinedAt and seen["Play works"]) do
	joinedAt = player:GetAttribute("JoinedAt") :: number?
	task.wait()
end
for step, at in seen do
	print(`[timing] joined at {joinedAt}, {step}: {at - joinedAt :: number} ms`)
end
