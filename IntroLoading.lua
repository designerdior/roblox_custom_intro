local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local LOGO_ASSET_ID = "138142039362886"
local INTRO_SOUND_ID = "85622316214958"

local PRELOAD_FOLDER_NAME = "LoadingAssets"

local MINIMUM_LOADING_TIME = 2.4
local MAX_PRELOAD_ASSETS = 120
local PRELOAD_BATCH_SIZE = 8

local INTRO_SOUND_VOLUME = 0.6
local INTRO_SOUND_PLAYBACK_SPEED = 1

local FIRST_BACKGROUND_PULSE_DELAY = 0.05
local BACKGROUND_PULSE_DELAY = 0.30
local BACKGROUND_PULSE_TIME = 0.35
local BACKGROUND_PULSE_COLOR = Color3.fromRGB(7, 7, 7)

local AVATAR_PULSE_TRANSPARENCY = 0.80
local AVATAR_PULSE_SCALE_IN = 1.006
local AVATAR_PULSE_SCALE_OUT = 0.997

local PERFORMANCE_MODE = true

local function normalizeAssetId(id)
	id = tostring(id or ""):gsub("%s+", "")

	if id == "" then
		return ""
	end

	if id:match("^rbxassetid://") then
		return id
	end

	id = id:gsub("[^%d]", "")

	if id == "" then
		return ""
	end

	return "rbxassetid://" .. id
end

local function tween(instance, duration, properties, easingStyle, easingDirection)
	local info = TweenInfo.new(
		duration,
		easingStyle or Enum.EasingStyle.Quad,
		easingDirection or Enum.EasingDirection.Out
	)

	local createdTween = TweenService:Create(instance, info, properties)
	createdTween:Play()
	return createdTween
end

local function shorten(text, maxLength)
	text = tostring(text or "")

	if #text <= maxLength then
		return text
	end

	return text:sub(1, maxLength - 3) .. "..."
end

local function isPreloadable(instance)
	local className = instance.ClassName

	return className == "ImageLabel"
		or className == "ImageButton"
		or className == "Decal"
		or className == "Texture"
		or className == "Sound"
		or className == "MeshPart"
		or className == "SpecialMesh"
		or className == "Animation"
		or className == "VideoFrame"
		or className == "ParticleEmitter"
		or className == "Beam"
		or className == "Trail"
		or className == "SurfaceAppearance"
		or className == "Sky"
		or className == "Shirt"
		or className == "Pants"
		or className == "ShirtGraphic"
end

local function safePreload(objects, callback)
	local success, err = pcall(function()
		if callback then
			ContentProvider:PreloadAsync(objects, callback)
		else
			ContentProvider:PreloadAsync(objects)
		end
	end)

	if not success then
		warn("[LoadingScreen] Preload error:", err)
	end

	return success
end

local logoImageId = normalizeAssetId(LOGO_ASSET_ID)
local introSoundId = normalizeAssetId(INTRO_SOUND_ID)

ReplicatedFirst:RemoveDefaultLoadingScreen()

local startedAt = os.clock()
local loadingActive = true

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PremiumCommunityLoadingScreen"
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local background = Instance.new("Frame")
background.Name = "Background"
background.Size = UDim2.fromScale(1, 1)
background.Position = UDim2.fromScale(0, 0)
background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
background.BackgroundTransparency = 0
background.BorderSizePixel = 0
background.ZIndex = 1
background.Parent = screenGui

local centerFrame = Instance.new("Frame")
centerFrame.Name = "CenterFrame"
centerFrame.AnchorPoint = Vector2.new(0.5, 0.5)
centerFrame.Position = UDim2.fromScale(0.5, 0.5)
centerFrame.Size = UDim2.fromOffset(520, 360)
centerFrame.BackgroundTransparency = 1
centerFrame.ZIndex = 2
centerFrame.Parent = background

local avatarImage = Instance.new("ImageLabel")
avatarImage.Name = "PlayerAvatarBackground"
avatarImage.AnchorPoint = Vector2.new(0.5, 0.5)
avatarImage.Position = UDim2.fromScale(0.5, 0.43)
avatarImage.Size = UDim2.fromOffset(630, 630)
avatarImage.BackgroundTransparency = 1
avatarImage.ImageTransparency = 1
avatarImage.ImageColor3 = Color3.fromRGB(120, 120, 120)
avatarImage.ScaleType = Enum.ScaleType.Fit
avatarImage.ZIndex = 1
avatarImage.Parent = centerFrame

local avatarScale = Instance.new("UIScale")
avatarScale.Scale = AVATAR_PULSE_SCALE_OUT
avatarScale.Parent = avatarImage

local avatarGradient = Instance.new("UIGradient")
avatarGradient.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 1),
	NumberSequenceKeypoint.new(0.18, 0.52),
	NumberSequenceKeypoint.new(0.5, 0.12),
	NumberSequenceKeypoint.new(0.82, 0.52),
	NumberSequenceKeypoint.new(1, 1),
})
avatarGradient.Parent = avatarImage

local logoCard = Instance.new("Frame")
logoCard.Name = "LogoCard"
logoCard.AnchorPoint = Vector2.new(0.5, 0.5)
logoCard.Position = UDim2.fromScale(0.5, 0.39)
logoCard.Size = UDim2.fromOffset(170, 170)
logoCard.BackgroundColor3 = Color3.fromRGB(13, 13, 13)
logoCard.BackgroundTransparency = 1
logoCard.BorderSizePixel = 0
logoCard.ClipsDescendants = true
logoCard.ZIndex = 3
logoCard.Parent = centerFrame

local logoCardCorner = Instance.new("UICorner")
logoCardCorner.CornerRadius = UDim.new(0, 28)
logoCardCorner.Parent = logoCard

local logoScale = Instance.new("UIScale")
logoScale.Scale = 0.92
logoScale.Parent = logoCard

local logo = Instance.new("ImageLabel")
logo.Name = "Logo"
logo.Position = UDim2.new(0, 14, 0, 14)
logo.Size = UDim2.new(1, -28, 1, -28)
logo.BackgroundTransparency = 1
logo.Image = logoImageId
logo.ImageTransparency = 1
logo.ScaleType = Enum.ScaleType.Fit
logo.ZIndex = 4
logo.Parent = logoCard

local logoCorner = Instance.new("UICorner")
logoCorner.CornerRadius = UDim.new(0, 20)
logoCorner.Parent = logo

local loadingFrame = Instance.new("Frame")
loadingFrame.Name = "LoadingFrame"
loadingFrame.AnchorPoint = Vector2.new(0.5, 0.5)
loadingFrame.Position = UDim2.fromScale(0.5, 0.68)
loadingFrame.Size = UDim2.fromOffset(440, 92)
loadingFrame.BackgroundTransparency = 1
loadingFrame.ZIndex = 3
loadingFrame.Parent = centerFrame

local statusText = Instance.new("TextLabel")
statusText.Name = "StatusText"
statusText.BackgroundTransparency = 1
statusText.Position = UDim2.new(0, 0, 0, 0)
statusText.Size = UDim2.new(1, 0, 0, 24)
statusText.Text = "Connecting..."
statusText.TextColor3 = Color3.fromRGB(232, 232, 232)
statusText.TextTransparency = 1
statusText.Font = Enum.Font.GothamMedium
statusText.TextSize = 15
statusText.TextXAlignment = Enum.TextXAlignment.Center
statusText.ZIndex = 4
statusText.Parent = loadingFrame

local barBackground = Instance.new("Frame")
barBackground.Name = "BarBackground"
barBackground.AnchorPoint = Vector2.new(0.5, 0)
barBackground.Position = UDim2.new(0.5, 0, 0, 36)
barBackground.Size = UDim2.new(1, 0, 0, 10)
barBackground.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
barBackground.BackgroundTransparency = 1
barBackground.BorderSizePixel = 0
barBackground.ZIndex = 4
barBackground.Parent = loadingFrame

local barBackgroundCorner = Instance.new("UICorner")
barBackgroundCorner.CornerRadius = UDim.new(1, 0)
barBackgroundCorner.Parent = barBackground

local barFill = Instance.new("Frame")
barFill.Name = "BarFill"
barFill.Size = UDim2.fromScale(0, 1)
barFill.Position = UDim2.fromScale(0, 0)
barFill.BackgroundColor3 = Color3.fromRGB(235, 235, 235)
barFill.BackgroundTransparency = 1
barFill.BorderSizePixel = 0
barFill.ZIndex = 5
barFill.Parent = barBackground

local barFillCorner = Instance.new("UICorner")
barFillCorner.CornerRadius = UDim.new(1, 0)
barFillCorner.Parent = barFill

local barFillGradient = Instance.new("UIGradient")
barFillGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(225, 225, 225)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
})
barFillGradient.Parent = barFill

local percentText = Instance.new("TextLabel")
percentText.Name = "PercentText"
percentText.BackgroundTransparency = 1
percentText.Position = UDim2.new(0, 0, 0, 56)
percentText.Size = UDim2.new(1, 0, 0, 22)
percentText.Text = "0%"
percentText.TextColor3 = Color3.fromRGB(175, 175, 175)
percentText.TextTransparency = 1
percentText.Font = Enum.Font.Gotham
percentText.TextSize = 13
percentText.TextXAlignment = Enum.TextXAlignment.Center
percentText.ZIndex = 4
percentText.Parent = loadingFrame

local introSound

if introSoundId ~= "" then
	introSound = Instance.new("Sound")
	introSound.Name = "CommunityIntroSound"
	introSound.SoundId = introSoundId
	introSound.Volume = INTRO_SOUND_VOLUME
	introSound.PlaybackSpeed = INTRO_SOUND_PLAYBACK_SPEED
	introSound.Looped = false
	introSound.Parent = SoundService
end

local avatarLoaded = false

local avatarSuccess, avatarContent = pcall(function()
	local thumbnailContent = Players:GetUserThumbnailAsync(
		player.UserId,
		Enum.ThumbnailType.AvatarBust,
		Enum.ThumbnailSize.Size420x420
	)

	return thumbnailContent
end)

if avatarSuccess and avatarContent then
	avatarImage.Image = avatarContent
	avatarLoaded = true
end

if avatarLoaded then
	pcall(function()
		ContentProvider:PreloadAsync({ avatarImage })
	end)
end

task.spawn(function()
	task.wait(FIRST_BACKGROUND_PULSE_DELAY)

	while loadingActive and screenGui.Parent do
		if not loadingActive or not screenGui.Parent then
			break
		end

		local pulseIn = tween(
			background,
			BACKGROUND_PULSE_TIME,
			{ BackgroundColor3 = BACKGROUND_PULSE_COLOR },
			Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut
		)

		if avatarLoaded and avatarImage and avatarImage.Parent then
			tween(
				avatarImage,
				BACKGROUND_PULSE_TIME,
				{ ImageTransparency = AVATAR_PULSE_TRANSPARENCY },
				Enum.EasingStyle.Sine,
				Enum.EasingDirection.InOut
			)

			tween(
				avatarScale,
				BACKGROUND_PULSE_TIME,
				{ Scale = AVATAR_PULSE_SCALE_IN },
				Enum.EasingStyle.Sine,
				Enum.EasingDirection.InOut
			)
		end

		pulseIn.Completed:Wait()

		if not loadingActive or not screenGui.Parent then
			break
		end

		local pulseOut = tween(
			background,
			BACKGROUND_PULSE_TIME,
			{ BackgroundColor3 = Color3.fromRGB(0, 0, 0) },
			Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut
		)

		if avatarLoaded and avatarImage and avatarImage.Parent then
			tween(
				avatarImage,
				BACKGROUND_PULSE_TIME,
				{ ImageTransparency = 1 },
				Enum.EasingStyle.Sine,
				Enum.EasingDirection.InOut
			)

			tween(
				avatarScale,
				BACKGROUND_PULSE_TIME,
				{ Scale = AVATAR_PULSE_SCALE_OUT },
				Enum.EasingStyle.Sine,
				Enum.EasingDirection.InOut
			)
		end

		pulseOut.Completed:Wait()

		task.wait(BACKGROUND_PULSE_DELAY)
	end
end)

local lastProgressTweenTime = 0

local function setProgress(alpha, label, instant)
	alpha = math.clamp(alpha, 0, 1)

	statusText.Text = shorten(label or "Loading...", 58)
	percentText.Text = tostring(math.floor(alpha * 100 + 0.5)) .. "%"

	local now = os.clock()

	if instant or now - lastProgressTweenTime > 0.06 or alpha >= 1 then
		lastProgressTweenTime = now

		tween(
			barFill,
			0.18,
			{ Size = UDim2.fromScale(alpha, 1) },
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out
		)
	else
		barFill.Size = UDim2.fromScale(alpha, 1)
	end
end

safePreload({ logo })

if introSound then
	task.spawn(function()
		safePreload({ introSound })
	end)
end

tween(logoCard, 0.8, { BackgroundTransparency = 0.08 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
tween(logo, 0.8, { ImageTransparency = 0 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
tween(logoScale, 0.8, { Scale = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

task.delay(0.12, function()
	if introSound then
		pcall(function()
			introSound:Play()
		end)

		introSound.Ended:Once(function()
			if introSound then
				introSound:Destroy()
			end
		end)
	end
end)

task.wait(0.85)

local logoMove = tween(
	logoCard,
	0.95,
	{ Position = UDim2.fromScale(0.5, 0.28) },
	Enum.EasingStyle.Quint,
	Enum.EasingDirection.InOut
)

logoMove.Completed:Wait()

tween(statusText, 0.5, { TextTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
tween(percentText, 0.5, { TextTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
tween(barBackground, 0.5, { BackgroundTransparency = 0.18 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
tween(barFill, 0.5, { BackgroundTransparency = 0 }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

setProgress(0.04, "Connecting to the game...", true)

if not game:IsLoaded() then
	game.Loaded:Wait()
end

setProgress(0.12, "Preparing Game Datas...")

local assetsToPreload = {}
local seen = {}

local function addAsset(instance)
	if not instance then
		return
	end

	if seen[instance] then
		return
	end

	if not isPreloadable(instance) then
		return
	end

	seen[instance] = true
	table.insert(assetsToPreload, instance)
end

addAsset(logo)

if introSound then
	addAsset(introSound)
end

local preloadFolder = ReplicatedStorage:FindFirstChild(PRELOAD_FOLDER_NAME)

if preloadFolder then
	local descendants = preloadFolder:GetDescendants()

	for _, descendant in ipairs(descendants) do
		if #assetsToPreload >= MAX_PRELOAD_ASSETS then
			break
		end

		addAsset(descendant)

		if PERFORMANCE_MODE then
			task.wait()
		end
	end
end

local totalAssets = #assetsToPreload

if totalAssets == 0 then
	setProgress(0.92, "There is no additional content to download...")
	task.wait(0.25)
else
	local loadedCount = 0

	for startIndex = 1, totalAssets, PRELOAD_BATCH_SIZE do
		local batch = {}

		for i = startIndex, math.min(startIndex + PRELOAD_BATCH_SIZE - 1, totalAssets) do
			table.insert(batch, assetsToPreload[i])
		end

		local batchName = batch[1] and batch[1].Name or "Asset"
		local loadedBeforeBatch = loadedCount

		setProgress(
			0.12 + 0.8 * (loadedCount / totalAssets),
			"Preloading Assets: " .. shorten(batchName, 32) .. "..."
		)

		local callbackCount = 0

		safePreload(batch, function(contentId, assetFetchStatus)
			callbackCount += 1

			local statusName = tostring(assetFetchStatus):gsub("Enum.AssetFetchStatus.", "")
			local visualLoaded = math.min(totalAssets, loadedBeforeBatch + callbackCount)

			setProgress(
				0.12 + 0.8 * (visualLoaded / totalAssets),
				"Asset: " .. shorten(contentId, 34) .. " / " .. statusName
			)
		end)

		loadedCount = math.min(totalAssets, loadedCount + #batch)

		setProgress(
			0.12 + 0.8 * (loadedCount / totalAssets),
			"Optimizing..."
		)

		task.wait()
	end
end

setProgress(0.96, "Interface Preparation...")
task.wait(0.2)

local elapsed = os.clock() - startedAt

if elapsed < MINIMUM_LOADING_TIME then
	task.wait(MINIMUM_LOADING_TIME - elapsed)
end

setProgress(1, "Joined!")

task.wait(0.35)

loadingActive = false

local fadeTime = 0.78

tween(avatarImage, fadeTime, { ImageTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
tween(logo, fadeTime, { ImageTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
tween(logoCard, fadeTime, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
tween(statusText, fadeTime, { TextTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
tween(percentText, fadeTime, { TextTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
tween(barBackground, fadeTime, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
tween(barFill, fadeTime, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

local bgFade = tween(
	background,
	fadeTime,
	{ BackgroundTransparency = 1 },
	Enum.EasingStyle.Quad,
	Enum.EasingDirection.InOut
)

bgFade.Completed:Wait()

screenGui:Destroy()
