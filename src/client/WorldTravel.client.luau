--!strict
-- The client's side of travelling between worlds: swaps the map behind the
-- travel screen, then starts the world once the player can see it. The
-- steps are described in the server's `Worlds` module.

local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Scene = require(ReplicatedFirst:WaitForChild("First"):WaitForChild("Scene") :: ModuleScript) :: any

local Shared = ReplicatedStorage:WaitForChild("Shared")
local travel = Shared:WaitForChild("Travel") :: RemoteEvent
local doorEntered = Shared:WaitForChild("DoorEntered") :: RemoteEvent
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local currentWorld: Model? = nil
local stopWorld: (() -> ())? = nil

local function unloadWorld()
	if stopWorld then
		task.spawn(stopWorld)
		stopWorld = nil
	end
	if currentWorld then
		currentWorld:Destroy()
		currentWorld = nil
	end
end

local function receiveWorld(): Model
	local incoming = playerGui:WaitForChild("IncomingWorld", math.huge)
	while #incoming:GetDescendants() < incoming:GetAttribute("Descendants") do
		incoming.DescendantAdded:Wait()
	end

	-- The server deletes the original once we have loaded.
	local world = incoming:FindFirstChildOfClass("Model"):Clone()
	world.Parent = workspace
	return world
end

local function connectDoors(world: Model)
	local doors = world:FindFirstChild("Doors")
	if not doors then
		return
	end
	for _, door in doors:GetChildren() do
		(door :: BasePart).Touched:Connect(function(hit)
			if player.Character and hit:IsDescendantOf(player.Character) and player:GetAttribute("World") then
				doorEntered:FireServer(door:GetAttribute("Destination"))
			end
		end)
	end
end

-- A world's own code lives in a `Start` ModuleScript inside its map. It returns
-- a function that takes the map, and may return another to run on leaving.
local function startWorld(world: Model)
	connectDoors(world)

	local start = world:FindFirstChild("Start")
	if start then
		task.spawn(function()
			local stop = (require(start :: ModuleScript) :: any)(world)
			if currentWorld == world then
				stopWorld = stop
			elseif stop then
				stop()
			end
		end)
	end
end

travel.OnClientEvent:Connect(function()
	Scene.cover()
	unloadWorld()
	travel:FireServer("Covered")

	local world = receiveWorld()
	currentWorld = world
	travel:FireServer("Loaded")
	while not player:GetAttribute("World") do
		player:GetAttributeChangedSignal("World"):Wait()
	end

	Scene.uncover()
	startWorld(world)
end)
