--!strict
-- Shows the loading screen as soon as the player joins, and turns it into the
-- main menu once Play can start the game.

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Scene = require(script.Parent:WaitForChild("Scene") :: ModuleScript) :: any

Scene.open()
ReplicatedFirst:RemoveDefaultLoadingScreen()

-- The server and WorldTravel pick the request up as soon as they are running.
task.spawn(function()
	local shared = ReplicatedStorage:WaitForChild("Shared", math.huge)
	local playRequested = shared:WaitForChild("PlayRequested", math.huge) :: RemoteEvent
	Scene.offerPlay(function()
		playRequested:FireServer()
	end)
end)

-- Lets the first frame be drawn before the pictures take their time.
RunService.PreRender:Wait()
task.wait()
Scene.loadPictures()
Scene.wake()
