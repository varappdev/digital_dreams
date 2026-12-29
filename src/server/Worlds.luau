--!strict
-- Sends players between worlds. Each player's client gets its own copy of the
-- world they are in, built at the origin, so the server's Workspace holds none.
--
-- The `Travel` remote carries the steps of one journey:
--   server -> client            cover the screen
--   client -> server "Covered"  the server moves the character and sends the map
--   client -> server "Loaded"   the server sets `World` and lets the player go
--
-- The player's `World` attribute is nil in the main menu and between worlds.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

type Journey = { destination: string, incoming: Folder? }

local SPAWN_POSITION = Vector3.zero

local maps = ServerStorage.Maps
local travel = ReplicatedStorage.Shared.Travel :: RemoteEvent
local doorEntered = ReplicatedStorage.Shared.DoorEntered :: RemoteEvent
local characterPivots = ReplicatedStorage.Shared.CharacterPivots :: RemoteEvent

local journeys: { [Player]: Journey } = {}

local Worlds = {}

-- Stands the character at the origin, held still unless they are in a world.
function Worlds.placeCharacter(player: Player, character: Model)
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		return
	end

	-- The pivot is in the middle of the root part, so raise it to put the feet
	-- at the spawn position.
	local height = humanoid.HipHeight + root.Size.Y / 2
	character:PivotTo(CFrame.new(SPAWN_POSITION + Vector3.yAxis * height))
	root.AssemblyLinearVelocity = Vector3.zero

	local held = player:GetAttribute("World") == nil
	root.Anchored = held
	-- Only the client has a floor, so the server must not simulate the fall.
	if not held and root:IsDescendantOf(workspace) then
		root:SetNetworkOwner(player)
	end
end

-- Returns false if the player is already on their way somewhere.
function Worlds.travel(player: Player, destination: string): boolean
	assert(maps:FindFirstChild(destination), `There is no world called {destination}`)
	if journeys[player] then
		return false
	end

	journeys[player] = { destination = destination }
	player:SetAttribute("World", nil)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.Anchored = true
	end
	travel:FireClient(player)
	return true
end

local function sendMap(player: Player, journey: Journey)
	local map = maps[journey.destination]:Clone()
	local incoming = Instance.new("Folder")
	incoming.Name = "IncomingWorld"
	-- Lets the client tell when everything has arrived.
	incoming:SetAttribute("Descendants", #map:GetDescendants() + 1)
	map.Parent = incoming
	-- Only this player receives what is in their PlayerGui.
	incoming.Parent = player:FindFirstChildOfClass("PlayerGui")
	journey.incoming = incoming
end

-- Clients miss the movement of characters they are hiding, and one standing
-- still sends no more of it. So tell the newcomer where everyone in the world
-- is, and everyone where the newcomer is.
local function sharePivots(newcomer: Player)
	local world = newcomer:GetAttribute("World")
	local present = {}
	for _, player in Players:GetPlayers() do
		if player ~= newcomer and player:GetAttribute("World") == world then
			if player.Character then
				table.insert(present, { player = player, pivot = player.Character:GetPivot() })
			end
			if newcomer.Character then
				characterPivots:FireClient(player, { { player = newcomer, pivot = newcomer.Character:GetPivot() } })
			end
		end
	end
	characterPivots:FireClient(newcomer, present)
end

travel.OnServerEvent:Connect(function(player, step)
	local journey = journeys[player]
	if not journey then
		return
	end

	if step == "Covered" and not journey.incoming then
		if player.Character then
			Worlds.placeCharacter(player, player.Character)
		end
		sendMap(player, journey)
	elseif step == "Loaded" and journey.incoming then
		journey.incoming:Destroy()
		journeys[player] = nil
		player:SetAttribute("World", journey.destination)
		if player.Character then
			Worlds.placeCharacter(player, player.Character)
		end
		sharePivots(player)
	end
end)

doorEntered.OnServerEvent:Connect(function(player, destination)
	local world = player:GetAttribute("World")
	local doors = world and maps[world]:FindFirstChild("Doors")
	if not doors then
		return
	end

	-- Only accept places that the player's current world leads to.
	for _, door in doors:GetChildren() do
		if door:GetAttribute("Destination") == destination then
			Worlds.travel(player, destination)
			return
		end
	end
end)

Players.PlayerRemoving:Connect(function(player)
	journeys[player] = nil
end)

return Worlds
