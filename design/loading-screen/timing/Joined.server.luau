--!strict
-- Stamps each player with when they joined, for Timing.client.luau.
local Players = game:GetService("Players")

local function stamp(player: Player)
	player:SetAttribute("JoinedAt", DateTime.now().UnixTimestampMillis)
end
Players.PlayerAdded:Connect(stamp)
for _, player in Players:GetPlayers() do
	stamp(player)
end
