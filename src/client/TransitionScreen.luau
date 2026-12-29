--!strict
-- The screen shown while travelling between worlds. `cover` and `uncover` yield
-- until the screen has finished fading.

local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Theme = require(ReplicatedFirst:WaitForChild("First"):WaitForChild("Theme") :: ModuleScript) :: any
local React = require(ReplicatedStorage.Packages.react) :: any
local ReactRoblox = require(ReplicatedStorage.Packages["react-roblox"]) :: any

local FADE = TweenInfo.new(0.5)
local PULSE = TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

local e = React.createElement

local function Screen(props: { covered: boolean, onFaded: () -> () })
	local coverRef = React.useRef(nil)
	local dotsRef = React.useRef(nil)

	React.useEffect(function()
		local fade = TweenService:Create(coverRef.current, FADE, {
			GroupTransparency = if props.covered then 0 else 1,
		})
		local connection = fade.Completed:Once(props.onFaded)
		fade:Play()
		return function()
			connection:Disconnect()
			fade:Cancel()
		end
	end, { props.covered })

	React.useEffect(function()
		local pulse = TweenService:Create(dotsRef.current, PULSE, { TextTransparency = 0.8 })
		pulse:Play()
		return function()
			pulse:Cancel()
		end
	end, {})

	return e("ScreenGui", {
		DisplayOrder = 1100,
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.None,
	}, {
		Cover = e("CanvasGroup", {
			ref = coverRef,
			Active = true,
			BackgroundColor3 = Theme.Background,
			BorderSizePixel = 0,
			GroupTransparency = 1,
			Size = UDim2.fromScale(1, 1),
		}, {
			Dots = e("TextLabel", {
				ref = dotsRef,
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Font = Theme.Font,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromOffset(240, 48),
				Text = ". . .",
				TextColor3 = Theme.Accent,
				TextSize = 36,
			}),
		}),
	})
end

local root = ReactRoblox.createRoot(Instance.new("Folder"))
local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

local function fadeTo(covered: boolean)
	local thread = coroutine.running()
	root:render(ReactRoblox.createPortal({
		TransitionScreen = e(Screen, {
			covered = covered,
			onFaded = function()
				task.spawn(thread)
			end,
		}),
	}, playerGui))
	coroutine.yield()
end

local TransitionScreen = {}

function TransitionScreen.cover()
	fadeTo(true)
end

function TransitionScreen.uncover()
	fadeTo(false)
	root:render(nil)
end

return TransitionScreen
