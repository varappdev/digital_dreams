--!strict
-- The main menu. Mounts under the loading screen, which fades out to reveal it,
-- and goes away behind the transition screen once the player is in a world.

local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local First = ReplicatedFirst:WaitForChild("First")
local Background = require(First:WaitForChild("Background") :: ModuleScript) :: any
local Theme = require(First:WaitForChild("Theme") :: ModuleScript) :: any

local React = require(ReplicatedStorage.Packages.react) :: any
local ReactRoblox = require(ReplicatedStorage.Packages["react-roblox"]) :: any

local BUTTON_FADE = TweenInfo.new(0.4)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local playRequested = ReplicatedStorage.Shared.PlayRequested :: RemoteEvent
local e = React.createElement

local function PlayButton(props: { disabled: boolean, onActivated: () -> () })
	local ref = React.useRef(nil)
	local highlighted, setHighlighted = React.useState(false)

	React.useEffect(function()
		TweenService:Create(ref.current, BUTTON_FADE, { BackgroundTransparency = 0, TextTransparency = 0 }):Play()
	end, {})

	-- Gamepads need something selected before they can press anything.
	React.useEffect(function()
		local function selectForGamepad()
			if UserInputService.PreferredInput == Enum.PreferredInput.Gamepad then
				GuiService.SelectedObject = ref.current
			end
		end
		selectForGamepad()
		local connection = UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(selectForGamepad)
		return function()
			connection:Disconnect()
		end
	end, {})

	return e("TextButton", {
		ref = ref,
		Active = not props.disabled,
		AnchorPoint = Vector2.new(0.5, 0),
		AutoButtonColor = false,
		BackgroundColor3 = if highlighted then Theme.Accent else Theme.Track,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Font = Theme.Font,
		Position = UDim2.new(0.5, 0, 0.5, 12),
		Selectable = not props.disabled,
		Size = UDim2.fromOffset(240, 48),
		Text = "PLAY",
		TextColor3 = if highlighted then Theme.Background else Theme.Text,
		TextSize = 24,
		TextTransparency = 1,
		[React.Event.Activated] = if props.disabled then nil else props.onActivated,
		[React.Event.MouseEnter] = function()
			setHighlighted(true)
		end,
		[React.Event.MouseLeave] = function()
			setHighlighted(false)
		end,
		[React.Event.SelectionGained] = function()
			setHighlighted(true)
		end,
		[React.Event.SelectionLost] = function()
			setHighlighted(false)
		end,
	})
end

local function MainMenu(props: { onClosed: () -> () })
	local starting, setStarting = React.useState(false)
	local revealed, setRevealed = React.useState(false)

	-- The loading screen is see-through, so the button waits for it to go.
	React.useEffect(function()
		local loadingScreen = playerGui:FindFirstChild("LoadingScreen")
		if not loadingScreen then
			setRevealed(true)
			return
		end

		local connection = loadingScreen.Destroying:Once(function()
			setRevealed(true)
		end)
		return function()
			connection:Disconnect()
		end
	end, {})

	React.useEffect(function()
		if not starting then
			return
		end

		local connection = player:GetAttributeChangedSignal("World"):Once(function()
			Background.hide()
			props.onClosed()
		end)
		playRequested:FireServer()
		return function()
			connection:Disconnect()
		end
	end, { starting })

	return e("ScreenGui", {
		DisplayOrder = 950,
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.None,
	}, {
		Title = e("TextLabel", Theme.Title),
		Play = revealed and e(PlayButton, {
			disabled = starting,
			onActivated = function()
				setStarting(true)
			end,
		}),
	})
end

local root = ReactRoblox.createRoot(Instance.new("Folder"))
root:render(ReactRoblox.createPortal({
	MainMenu = e(MainMenu, {
		onClosed = function()
			root:unmount()
		end,
	}),
}, playerGui))
