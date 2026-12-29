--!strict
-- The client's side of travelling between worlds: swaps the map behind the
-- transition screen, then starts the world once the player can see it. The
-- steps are described in the server's `Worlds` module.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local TransitionScreen = require(script.Parent:WaitForChild("TransitionScreen") :: ModuleScript) :: any

-- Stops the screen from flashing by when a world arrives quickly.
local MINIMUM_SECONDS = 1

local travel = ReplicatedStorage.Shared.Travel :: RemoteEvent
local doorEntered = ReplicatedStorage.Shared.DoorEntered :: RemoteEvent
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
	TransitionScreen.cover()
	local coveredAt = os.clock()
	unloadWorld()
	travel:FireServer("Covered")

	local world = receiveWorld()
	currentWorld = world
	task.wait(MINIMUM_SECONDS - (os.clock() - coveredAt))
	travel:FireServer("Loaded")
	while not player:GetAttribute("World") do
		player:GetAttributeChangedSignal("World"):Wait()
	end

	TransitionScreen.uncover()
	startWorld(world)
end)
