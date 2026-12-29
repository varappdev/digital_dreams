--!strict
-- Holds each player's character still at the origin until they have loaded.
-- Sets the player's `Loaded` attribute once they are free to move.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FREEZE_CFRAME = CFrame.identity

local loadingFinished = ReplicatedStorage.Shared.LoadingFinished :: RemoteEvent

-- Where each frozen character would have spawned, to put it back on release.
local spawnPivots: { [Model]: CFrame } = {}
local clientFinished: { [Player]: true } = {}

local function freeze(player: Player, character: Model)
	local root = character:WaitForChild("HumanoidRootPart", 10) :: BasePart?
	if not root or not character.Parent or player:GetAttribute("Loaded") then
		return
	end

	spawnPivots[character] = character:GetPivot()
	character.Destroying:Once(function()
		spawnPivots[character] = nil
	end)

	root.Anchored = true
	character:PivotTo(FREEZE_CFRAME)
end

local function release(character: Model)
	local spawnPivot = spawnPivots[character]
	local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
	spawnPivots[character] = nil
	if not spawnPivot or not root then
		return
	end

	character:PivotTo(spawnPivot)
	root.Anchored = false
end

-- Presence stays at Loading while a pre-roll ad covers the game, so the
-- client's own report is not enough.
local function tryFinish(player: Player)
	if
		player:GetAttribute("Loaded")
		or not clientFinished[player]
		or player.Presence ~= Enum.PlayerPresence.Connected
	then
		return
	end

	player:SetAttribute("Loaded", true)
	if player.Character then
		release(player.Character)
	end
end

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(function(character)
		freeze(player, character)
	end)
	if player.Character then
		task.spawn(freeze, player, player.Character)
	end

	player:GetPropertyChangedSignal("Presence"):Connect(function()
		tryFinish(player)
	end)
end

loadingFinished.OnServerEvent:Connect(function(player)
	clientFinished[player] = true
	tryFinish(player)
end)

Players.PlayerRemoving:Connect(function(player)
	clientFinished[player] = nil
end)

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
