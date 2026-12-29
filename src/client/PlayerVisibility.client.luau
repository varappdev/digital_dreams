--!strict
-- Shows only the players who are in the same world as this one. Every world is
-- built at the origin, so players in other worlds would otherwise overlap.
-- Hidden characters are taken out of this client's Workspace, which also
-- silences them.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local characterPivots = ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CharacterPivots") :: RemoteEvent
local localPlayer = Players.LocalPlayer

local function isVisible(player: Player): boolean
	local world = localPlayer:GetAttribute("World")
	return world ~= nil and player:GetAttribute("World") == world
end

local function update(player: Player)
	local character = player.Character
	if not character then
		return
	end

	if isVisible(player) then
		if not character.Parent then
			character.Parent = workspace
		end
	elseif character.Parent == workspace then
		character.Parent = nil
	end
end

local function onPlayerAdded(player: Player)
	if player == localPlayer then
		return
	end

	local function onCharacterAdded(character: Model)
		-- Deferred because a parent can't be changed while it is being set.
		character.AncestryChanged:Connect(function()
			if player.Character == character and character.Parent == workspace then
				task.defer(update, player)
			end
		end)
		task.defer(update, player)
	end

	player.CharacterAdded:Connect(onCharacterAdded)
	if player.Character then
		onCharacterAdded(player.Character)
	end
	player:GetAttributeChangedSignal("World"):Connect(function()
		update(player)
	end)
end

localPlayer:GetAttributeChangedSignal("World"):Connect(function()
	for _, player in Players:GetPlayers() do
		if player ~= localPlayer then
			update(player)
		end
	end
end)

-- Characters miss updates while hidden, so the server sends where they are.
characterPivots.OnClientEvent:Connect(function(entries: { { player: Player?, pivot: CFrame } })
	for _, entry in entries do
		local player = entry.player
		if player and player.Character and isVisible(player) then
			update(player)
			player.Character:PivotTo(entry.pivot)
		end
	end
end)

Players.PlayerAdded:Connect(onPlayerAdded)
for _, player in Players:GetPlayers() do
	onPlayerAdded(player)
end
