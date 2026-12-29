--!strict
-- Places every new character at the origin, and sends players to their first
-- world when they press Play in the main menu.

local PhysicsService = game:GetService("PhysicsService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Worlds = require(script.Parent.Worlds)

-- Save slots will decide this later.
local STARTING_WORLD = "Forest"

local playRequested = ReplicatedStorage.Shared.PlayRequested :: RemoteEvent

-- Players arrive at the same spot, so characters pass through each other.
local CHARACTERS = "Characters"
PhysicsService:RegisterCollisionGroup(CHARACTERS)
PhysicsService:CollisionGroupSetCollidable(CHARACTERS, CHARACTERS, false)

local function setCollisionGroup(instance: Instance)
	if instance:IsA("BasePart") then
		instance.CollisionGroup = CHARACTERS
	end
end

local function onCharacterAdded(player: Player, character: Model)
	character.DescendantAdded:Connect(setCollisionGroup)
	for _, descendant in character:GetDescendants() do
		setCollisionGroup(descendant)
	end

	character:WaitForChild("HumanoidRootPart", 10)
	character:WaitForChild("Humanoid", 10)
	if character.Parent then
		Worlds.placeCharacter(player, character)
	end
end

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end
end

playRequested.OnServerEvent:Connect(function(player)
	if not player:GetAttribute("World") then
		Worlds.travel(player, STARTING_WORLD)
	end
end)

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
