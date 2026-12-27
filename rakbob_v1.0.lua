-- rakbob movement gui
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local okAES, AvatarEditorService = pcall(function()
	return game:GetService("AvatarEditorService")
end)
game:GetService("GuiService"):SetGameplayPausedNotificationEnabled(false)
if not okAES then AvatarEditorService = nil end
local localPlayer = Players.LocalPlayer
local mouse = localPlayer:GetMouse()
local function getGuiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then return hui end
	local okCore, cg = pcall(function()
		return CoreGui.Name
	end)
	if okCore and cg then return CoreGui end
	return localPlayer:WaitForChild("PlayerGui")
end
local PARENT_GUI = getGuiParent()
local OLD_GUI = PARENT_GUI:FindFirstChild("RakbobOpfGui")
if OLD_GUI then OLD_GUI:Destroy() end
pcall(function() RunService:UnbindFromRenderStep("RakbobAntiBangRestore") end)
pcall(function() RunService:UnbindFromRenderStep("RakbobWeldSync") end)
-- palettes and theme
local BASE = {
	topTrim     = Color3.fromRGB(192, 57, 43),
	header      = Color3.fromRGB(223, 71, 53),
	headerBtn   = Color3.fromRGB(196, 56, 40),
	body        = Color3.fromRGB(238, 240, 243),
	drawer      = Color3.fromRGB(186, 194, 200),
	drawerBtn   = Color3.fromRGB(172, 180, 187),
	drawerAct   = Color3.fromRGB(204, 212, 218),
	drawerDel   = Color3.fromRGB(169, 50, 38),
	navBtn      = Color3.fromRGB(52, 73, 94),
	navHover    = Color3.fromRGB(72, 98, 125),
	targetBar   = Color3.fromRGB(44, 62, 80),
	inputBg     = Color3.fromRGB(255, 255, 255),
	dropBg      = Color3.fromRGB(36, 50, 66),
	dropHover   = Color3.fromRGB(56, 78, 102),
	textDark    = Color3.fromRGB(34, 42, 52),
	textMuted   = Color3.fromRGB(84, 98, 112),
	textWhite   = Color3.fromRGB(255, 255, 255),
	imguiBg     = Color3.fromRGB(22, 24, 30),
	imguiHead   = Color3.fromRGB(38, 52, 74),
	imguiLine   = Color3.fromRGB(78, 92, 116),
	active      = Color3.fromRGB(46, 204, 113),
	danger      = Color3.fromRGB(192, 57, 43),
	warn        = Color3.fromRGB(230, 126, 34),
	uniIdle     = Color3.fromRGB(22, 138, 156),
	uniHover    = Color3.fromRGB(40, 178, 198),
	turqIdle    = Color3.fromRGB(18, 108, 124),
	turqHover   = Color3.fromRGB(32, 156, 176),
	turqOn      = Color3.fromRGB(45, 212, 224),
}
local TAB_THEMES = {
	weld = {
		title = "weld",
		desc = "attach, bang, orbit & annoy physics",
		badge = Color3.fromRGB(142, 68, 173),
		cardA = Color3.fromRGB(155, 77, 202),
		cardB = Color3.fromRGB(125, 60, 152),
		cardC = Color3.fromRGB(91, 44, 111),
		btnIdle = Color3.fromRGB(124, 58, 158),
		btnHover = Color3.fromRGB(178, 108, 218),
		btnOn = Color3.fromRGB(46, 204, 113),
	},
	target = {
		title = "target",
		desc = "fling bursts, teleport & player tracking",
		badge = Color3.fromRGB(192, 57, 43),
		cardA = Color3.fromRGB(211, 84, 0),
		cardB = Color3.fromRGB(192, 57, 43),
		cardC = Color3.fromRGB(146, 43, 33),
		btnIdle = Color3.fromRGB(168, 48, 36),
		btnHover = Color3.fromRGB(231, 76, 60),
		btnOn = Color3.fromRGB(241, 196, 15),
	},
	self = {
		title = "self",
		desc = "character states, fly, speed & utility",
		badge = Color3.fromRGB(39, 174, 96),
		cardA = Color3.fromRGB(39, 174, 96),
		cardB = Color3.fromRGB(22, 160, 133),
		cardC = Color3.fromRGB(30, 132, 73),
		btnIdle = Color3.fromRGB(33, 150, 84),
		btnHover = Color3.fromRGB(58, 214, 124),
		btnOn = Color3.fromRGB(243, 156, 18),
	},
	useful = {
		title = "useful",
		desc = "imgui action esp, antibang, antifling & session",
		badge = Color3.fromRGB(41, 128, 185),
		cardA = Color3.fromRGB(212, 172, 13),
		cardB = Color3.fromRGB(41, 128, 185),
		cardC = Color3.fromRGB(31, 97, 141),
		btnIdle = Color3.fromRGB(34, 108, 158),
		btnHover = Color3.fromRGB(56, 156, 224),
		btnOn = Color3.fromRGB(46, 204, 113),
	},
}
local SUBTAB_STYLES = {
	attach = { color = Color3.fromRGB(142, 68, 173), dark = Color3.fromRGB(98, 48, 120),  icon = "link" },
	bang   = { color = Color3.fromRGB(192, 57, 43),  dark = Color3.fromRGB(132, 42, 33),  icon = "bang" },
	orbit  = { color = Color3.fromRGB(41, 128, 185), dark = Color3.fromRGB(30, 88, 128),  icon = "orbit" },
	annoy  = { color = Color3.fromRGB(211, 84, 0),   dark = Color3.fromRGB(144, 58, 4),   icon = "annoy" },
	states = { color = Color3.fromRGB(22, 160, 133), dark = Color3.fromRGB(16, 108, 90),  icon = "shield" },
	move   = { color = Color3.fromRGB(39, 174, 96),  dark = Color3.fromRGB(28, 118, 66),  icon = "speed" },
}
-- state and constants
local TAB_ORDER = { "weld", "target", "self", "useful" }
local WELD_MODES = {
	attach = {
		"attach", "head sit", "shoulder", "backpack", "cling", "ride",
		"hug", "piggyback", "stand on", "face hug", "under", "carry", "mirror", "carpet",
	},
	bang = {
		"bang", "doggy", "reverse bang", "head bang", "stepbro", "sit bang",
	},
	orbit = {
		"orbit", "vertical orbit", "figure 8", "spiral", "swarm", "halo",
		"tornado", "helicopter", "eclipse",
	},
	annoy = {
		"jitter", "bounce", "ragdoll spin", "pinball", "fling spin", "bodyblock",
		"camera block", "ground drag", "flashbang", "seizure", "mosquito", "stalker",
		"fling all", "fling aura", "touch fling",
	},
}
local HEAD_ANCHOR_MODES = {
	["head sit"] = true,
	["stand on"] = true,
	["face hug"] = true,
	["head bang"] = true,
	["helicopter"] = true,
	["camera block"] = true,
	["flashbang"] = true,
	["mosquito"] = true,
}
local BANG_MODES = {
	["bang"] = true,
	["doggy"] = true,
	["reverse bang"] = true,
	["head bang"] = true,
	["stepbro"] = true,
	["sit bang"] = true,
}
local BANG_ANIMS_R6 = {
	"rbxassetid://148840371",
}
local BANG_ANIM_R15 = "rbxassetid://5918726674"
local HUG_ANIMS_R6 = {
	"rbxassetid://283545583",
	"rbxassetid://225975820",
}
local HUG_ANIMS_R15 = {
	"rbxassetid://81622795631053",
}
local FACE_HUG_ANIMS_R15 = {
	"rbxassetid://74146582057902",
}
local SIT_MODES = {
	["head sit"] = true,
	["shoulder"] = true,
	["backpack"] = true,
	["piggyback"] = true,
	["sit bang"] = true,
}
local NO_TARGET_MODES = {
	["fling all"] = true,
	["fling aura"] = true,
	["touch fling"] = true,
}
local FREE_ROAM_MODES = {
	["fling aura"] = true,
	["touch fling"] = true,
}
local DISABLED_STATES = {
	Enum.HumanoidStateType.GettingUp,
	Enum.HumanoidStateType.Ragdoll,
	Enum.HumanoidStateType.FallingDown,
	Enum.HumanoidStateType.Climbing,
	Enum.HumanoidStateType.Swimming,
	Enum.HumanoidStateType.Physics,
}
local S = {
	alive = true,
	activeTab = "weld",
	weldSub = "attach",
	selfSub = "states",
	drawerOpen = false,
	minimized = false,
	target = nil,
	whitelist = {},
	weldActive = false,
	weldWasSit = false,
	weldMode = "attach",
	weldPhase = 0,
	weldLastClock = nil,
	weldRandVec = Vector3.zero,
	weldRandAng = Vector3.zero,
	weldShakeVec = Vector3.zero,
	weldAnchor = nil,
	weldRelCF = nil,
	carpetYaw = 0,
	bangAnimate = false,
	weldAnimTracks = {},
	weldAnimIds = nil,
	flingAllIdx = 1,
	flingAllNext = 0,
	auraReturnCF = nil,
	lastRoot = nil,
	repRootRoot = nil,
	repRootDesired = nil,
	repRootBound = nil,
	weldParams = {
		speed = 1,
		dist = 3,
		height = 0,
	},
	weldMods = {
		spin = false,
		flip = false,
		collide = false,
		shake = false,
		stare = false,
		reverse = false,
	},
	toggles = {
		loopFling = false,
		velFling = false,
		clickFling = false,
		view = false,
		lookAt = false,
		follow = false,
		copyAnims = false,
		espBox = false,
		noclip = false,
		infJump = false,
		freeze = false,
		fly = false,
		spinbot = false,
		antiFling = false,
		usefulAntiFling = false,
		noAnims = false,
		antiSit = false,
		antiVoid = false,
		actionEsp = false,
		antiBang = false,
		antiBangCsync = false,
		antiAfk = false,
		respawnPos = false,
	},
	moveParams = {
		walkspeed = { enabled = false, value = 16, default = 16 },
		jumppower = { enabled = false, value = 50, default = 50 },
		hipheight = { enabled = false, value = 0,  default = 0 },
		flyspeed  = { enabled = false, value = 60, default = 60 },
		animspeed = { enabled = false, value = 1,  default = 1 },
	},
	savedPos = nil,
	deathCFrame = nil,
	rigSwitchPending = false,
	rigReturnCF = nil,
	rigTargetCheck = nil,
	originCFrame = nil,
	returnLockCF = nil,
	returnLockUntil = 0,
	antiBangLifted = false,
	antiBangVel = Vector3.zero,
	antiBangOffset = 2.5,
	csyncApplied = false,
	csyncRealCF = nil,
	csyncRealVel = Vector3.zero,
	csyncOriginCF = nil,
	csyncPhaseEnd = 0,
	csyncCooldownUntil = 0,
	csyncHeight = -1500,
	csyncDuration = 0.5,
	origFallenHeight = nil,
	quickActive = false,
	quickTpReturnCF = nil,
	whatToDoTarget = nil,
	whatToDoTab = "fling",
	whatAnimStamp = 0,
	origPartCollide = {},
	otherPlayerCollide = {},
	origDefaults = nil,
	copiedTracks = {},
	espHighlight = nil,
	espEntries = {},
	connections = {},
	buttonRefreshers = {},
	sliderSyncs = {},
}
local UI = {}
local Fns = {}
local function addConn(conn)
	table.insert(S.connections, conn)
	return conn
end
local function tween(obj, dur, props, style, dir)
	if not obj or not obj.Parent then return nil end
	local tw = TweenService:Create(
		obj,
		TweenInfo.new(dur or 0.16, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
		props
	)
	tw:Play()
	return tw
end
-- ui and crisp icons
local function addStroke(obj, color, thickness)
	local st = Instance.new("UIStroke")
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Color = color or BASE.imguiLine
	st.Thickness = thickness or 1
	st.Parent = obj
	return st
end
local function addCorner(obj, rScale, rOffset)
	if not rScale and not rOffset then return nil end
	local c = Instance.new("UICorner")
	if typeof(rScale) == "UDim" then
		c.CornerRadius = rScale
	elseif typeof(rScale) == "UDim2" then
		c.CornerRadius = UDim.new(rScale.X.Scale, rScale.X.Offset)
	else
		c.CornerRadius = UDim.new(tonumber(rScale) or 0, tonumber(rOffset) or 0)
	end
	c.Parent = obj
	return c
end
local function drawRect(parent, x, y, w, h, color, rScale, rOffset, rot)
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.BackgroundColor3 = color or BASE.textWhite
	f.Position = UDim2.new(0, x, 0, y)
	f.Size = UDim2.new(0, w, 0, h)
	if rot then f.Rotation = rot end
	if rScale or rOffset then
		addCorner(f, rScale or 0, rOffset or 0)
	end
	f.Parent = parent
	return f
end
local function drawIcon(parent, kind, color)
	color = color or BASE.textWhite
	for _, c in ipairs(parent:GetChildren()) do
		if c:IsA("Frame") then c:Destroy() end
	end
	if kind == "menu" then
		drawRect(parent, 1, 2, 16, 2.5, color, 1, 0)
		drawRect(parent, 1, 7, 16, 2.5, color, 1, 0)
		drawRect(parent, 1, 12, 16, 2.5, color, 1, 0)
	elseif kind == "minus" then
		drawRect(parent, 2, 7, 12, 2.5, color, 1, 0)
	elseif kind == "close" then
		drawRect(parent, 1, 7, 14, 2.4, color, 1, 0, 45)
		drawRect(parent, 1, 7, 14, 2.4, color, 1, 0, -45)
	elseif kind == "arrow" then
		drawRect(parent, 2, 7, 9, 2, color, 1, 0)
		drawRect(parent, 7, 4.5, 6, 2, color, 1, 0, 42)
		drawRect(parent, 7, 9.5, 6, 2, color, 1, 0, -42)
	elseif kind == "weld" then
		local l1 = drawRect(parent, 1, 4, 8, 5, color, 1, 0, -40)
		l1.BackgroundTransparency = 1
		addStroke(l1, color, 1.8)
		local l2 = drawRect(parent, 7, 7, 8, 5, color, 1, 0, -40)
		l2.BackgroundTransparency = 1
		addStroke(l2, color, 1.8)
		drawRect(parent, 6, 7, 4, 2, color, 1, 0, -40)
	elseif kind == "target" then
		local ring = drawRect(parent, 2, 2, 12, 12, color, 1, 0)
		ring.BackgroundTransparency = 1
		addStroke(ring, color, 1.8)
		drawRect(parent, 7, 0, 2, 4, color, 1, 0)
		drawRect(parent, 7, 12, 2, 4, color, 1, 0)
		drawRect(parent, 0, 7, 4, 2, color, 1, 0)
		drawRect(parent, 12, 7, 4, 2, color, 1, 0)
		drawRect(parent, 6.5, 6.5, 3, 3, color, 1, 0)
	elseif kind == "self" then
		drawRect(parent, 5, 1, 6, 6, color, 1, 0)
		local clip = Instance.new("Frame")
		clip.BackgroundTransparency = 1
		clip.BorderSizePixel = 0
		clip.ClipsDescendants = true
		clip.Position = UDim2.new(0, 2, 0, 8)
		clip.Size = UDim2.new(0, 12, 0, 7)
		clip.Parent = parent
		drawRect(clip, 0, 0, 12, 12, color, 1, 0)
	elseif kind == "useful" then
		local globe = drawRect(parent, 1, 1, 14, 14, color, 1, 0)
		globe.BackgroundTransparency = 1
		addStroke(globe, color, 1.7)
		local meridian = drawRect(parent, 4.5, 1, 7, 14, color, 1, 0)
		meridian.BackgroundTransparency = 1
		addStroke(meridian, color, 1.3)
		drawRect(parent, 1.5, 7.2, 13, 1.6, color, 1, 0)
		drawRect(parent, 7.3, 1.5, 1.4, 13, color, 1, 0)
	elseif kind == "link" then
		local p1 = drawRect(parent, 1, 5, 7, 6, color, 1, 0)
		p1.BackgroundTransparency = 1
		addStroke(p1, color, 1.8)
		local p2 = drawRect(parent, 8, 5, 7, 6, color, 1, 0)
		p2.BackgroundTransparency = 1
		addStroke(p2, color, 1.8)
		drawRect(parent, 5, 7, 6, 2, color, 1, 0)
	elseif kind == "bang" then
		drawRect(parent, 1, 4.5, 6, 2, color, 1, 0, 38)
		drawRect(parent, 1, 9.5, 6, 2, color, 1, 0, -38)
		drawRect(parent, 5.5, 4.5, 6, 2, color, 1, 0, 38)
		drawRect(parent, 5.5, 9.5, 6, 2, color, 1, 0, -38)
		drawRect(parent, 12.5, 2, 2.5, 12, color, 1, 0)
	elseif kind == "orbit" then
		drawRect(parent, 5.5, 5.5, 5, 5, color, 1, 0)
		local ring = drawRect(parent, 1, 4, 14, 8, color, 1, 0, -25)
		ring.BackgroundTransparency = 1
		addStroke(ring, color, 1.5)
		drawRect(parent, 12, 2, 3, 3, color, 1, 0)
	elseif kind == "annoy" then
		drawRect(parent, 6, 1, 3, 7, color, 1, 0, 26)
		drawRect(parent, 4, 7, 8, 2.2, color, 1, 0)
		drawRect(parent, 7, 8, 3, 7, color, 1, 0, 26)
		drawRect(parent, 1.5, 3, 2.5, 2.5, color, 1, 0)
		drawRect(parent, 12, 10.5, 2.5, 2.5, color, 1, 0)
	elseif kind == "shield" then
		local rim = drawRect(parent, 3, 1.5, 10, 9, color, 0, 3)
		rim.BackgroundTransparency = 1
		addStroke(rim, color, 1.7)
		drawRect(parent, 4, 8, 8, 4, color, 1, 0)
		drawRect(parent, 6, 11, 4, 3.5, color, 1, 0)
		drawRect(parent, 7, 4, 2, 5, color, 1, 0)
		drawRect(parent, 5.5, 5.5, 5, 2, color, 1, 0)
	elseif kind == "speed" then
		drawRect(parent, 2, 4.5, 6, 2.2, color, 1, 0, 40)
		drawRect(parent, 2, 9.3, 6, 2.2, color, 1, 0, -40)
		drawRect(parent, 7.5, 4.5, 6, 2.2, color, 1, 0, 40)
		drawRect(parent, 7.5, 9.3, 6, 2.2, color, 1, 0, -40)
	end
end
local function makeCard(parent, pos, size, bgColor, titleText)
	local card = Instance.new("Frame")
	card.BorderSizePixel = 0
	card.BackgroundColor3 = bgColor
	card.Position = pos
	card.Size = size
	card.Parent = parent
	if titleText and titleText ~= "" then
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.new(0, 8, 0, 3)
		lbl.Size = UDim2.new(1, -16, 0, 17)
		lbl.Font = Enum.Font.SourceSansBold
		lbl.TextSize = 14
		lbl.Text = titleText
		lbl.TextColor3 = BASE.textWhite
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Parent = card
	end
	return card
end
local function makeButton(parent, pos, size, text, idleCol, hoverCol, onClick)
	local btn = Instance.new("TextButton")
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.BackgroundColor3 = idleCol
	btn.Position = pos
	btn.Size = size
	btn.Font = Enum.Font.SourceSansSemibold
	btn.TextSize = 15
	btn.Text = text
	btn.TextColor3 = BASE.textWhite
	btn.Parent = parent
	addConn(btn.MouseEnter:Connect(function()
		tween(btn, 0.12, { BackgroundColor3 = hoverCol })
	end))
	addConn(btn.MouseLeave:Connect(function()
		local targetCol = btn:GetAttribute("IsOn") and btn:GetAttribute("OnCol") or idleCol
		tween(btn, 0.14, { BackgroundColor3 = targetCol })
	end))
	if onClick then
		addConn(btn.MouseButton1Click:Connect(onClick))
	end
	return btn
end
local function makeToggleButton(parent, pos, size, text, idleCol, hoverCol, onCol, getFn, setFn)
	local btn = makeButton(parent, pos, size, text, idleCol, hoverCol, nil)
	btn:SetAttribute("OnCol", onCol)
	local bar = Instance.new("Frame")
	bar.BorderSizePixel = 0
	bar.Position = UDim2.new(0, 0, 0, 0)
	bar.Size = UDim2.new(0, 0, 1, 0)
	bar.BackgroundColor3 = BASE.textWhite
	bar.Parent = btn
	local function refresh(instant)
		local on = getFn() and true or false
		btn:SetAttribute("IsOn", on)
		local col = on and onCol or idleCol
		local tCol = on and BASE.textDark or BASE.textWhite
		local barSize = on and UDim2.new(0, 4, 1, 0) or UDim2.new(0, 0, 1, 0)
		if instant then
			btn.BackgroundColor3 = col
			btn.TextColor3 = tCol
			bar.Size = barSize
		else
			tween(btn, 0.14, { BackgroundColor3 = col, TextColor3 = tCol })
			tween(bar, 0.14, { Size = barSize })
		end
	end
	addConn(btn.MouseButton1Click:Connect(function()
		setFn(not getFn())
		refresh(false)
	end))
	addConn(btn.MouseLeave:Connect(function()
		refresh(false)
	end))
	table.insert(S.buttonRefreshers, function() refresh(false) end)
	refresh(true)
	return btn, refresh
end
local function makeCompactSlider(parent, pos, size, label, minVal, maxVal, step, getFn, setFn, fillCol)
	local wrap = Instance.new("Frame")
	wrap.BorderSizePixel = 0
	wrap.BackgroundColor3 = Color3.fromRGB(58, 30, 74)
	wrap.Position = pos
	wrap.Size = size
	wrap.Parent = parent
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.new(0, 6, 0, 2)
	lbl.Size = UDim2.new(1, -12, 0, 16)
	lbl.Font = Enum.Font.SourceSansBold
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = BASE.textWhite
	lbl.Parent = wrap
	local track = Instance.new("Frame")
	track.BorderSizePixel = 0
	track.BackgroundColor3 = Color3.fromRGB(32, 18, 42)
	track.Position = UDim2.new(0, 6, 0, 21)
	track.Size = UDim2.new(1, -12, 0, 8)
	track.Parent = wrap
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = fillCol or BASE.active
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.Parent = track
	local knob = Instance.new("Frame")
	knob.BorderSizePixel = 0
	knob.BackgroundColor3 = BASE.textWhite
	knob.Size = UDim2.new(0, 5, 1, 4)
	knob.Position = UDim2.new(0, -2, 0, -2)
	knob.Parent = track
	local dragging = false
	local function sync()
		local val = getFn()
		local pct = math.clamp((val - minVal) / (maxVal - minVal), 0, 1)
		fill.Size = UDim2.new(pct, 0, 1, 0)
		knob.Position = UDim2.new(pct, -2, 0, -2)
		lbl.Text = string.format("%s: %.2f", label, val)
	end
	local function updateFromX(px)
		local pct = math.clamp((px - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local raw = minVal + pct * (maxVal - minVal)
		local snapped = math.floor(raw / step + 0.5) * step
		snapped = math.clamp(snapped, minVal, maxVal)
		setFn(snapped)
		sync()
	end
	addConn(track.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			updateFromX(inp.Position.X)
		end
	end))
	addConn(UserInputService.InputChanged:Connect(function(inp)
		if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
			updateFromX(inp.Position.X)
		end
	end))
	addConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end))
	table.insert(S.sliderSyncs, sync)
	sync()
	return wrap
end
local function makeToggleSlider(parent, pos, size, label, minVal, maxVal, paramTbl, cardColor, onToggleFn, onChangeFn)
	local wrap = Instance.new("Frame")
	wrap.BorderSizePixel = 0
	wrap.BackgroundColor3 = Color3.fromRGB(40, 48, 58)
	wrap.Position = pos
	wrap.Size = size
	wrap.Parent = parent
	local chk = Instance.new("TextButton")
	chk.BorderSizePixel = 0
	chk.AutoButtonColor = false
	chk.Position = UDim2.new(0, 4, 0.5, -7)
	chk.Size = UDim2.new(0, 14, 0, 14)
	chk.Font = Enum.Font.SourceSansBold
	chk.TextSize = 13
	chk.TextColor3 = BASE.textDark
	chk.Parent = wrap
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.new(0, 24, 0, 0)
	lbl.Size = UDim2.new(0, 122, 1, 0)
	lbl.Font = Enum.Font.SourceSansSemibold
	lbl.TextSize = 14
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = BASE.textWhite
	lbl.Parent = wrap
	local track = Instance.new("Frame")
	track.BorderSizePixel = 0
	track.BackgroundColor3 = Color3.fromRGB(24, 28, 34)
	track.Position = UDim2.new(0, 150, 0.5, -4)
	track.Size = UDim2.new(1, -158, 0, 8)
	track.Parent = wrap
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.BackgroundColor3 = cardColor
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.Parent = track
	local knob = Instance.new("Frame")
	knob.BorderSizePixel = 0
	knob.BackgroundColor3 = BASE.textWhite
	knob.Size = UDim2.new(0, 6, 1, 4)
	knob.Position = UDim2.new(0, -3, 0, -2)
	knob.Parent = track
	local dragging = false
	local function sync()
		local pct = math.clamp((paramTbl.value - minVal) / (maxVal - minVal), 0, 1)
		fill.Size = UDim2.new(pct, 0, 1, 0)
		knob.Position = UDim2.new(pct, -3, 0, -2)
		tween(fill, 0.12, { BackgroundColor3 = paramTbl.enabled and BASE.active or cardColor })
		tween(chk, 0.12, { BackgroundColor3 = paramTbl.enabled and BASE.active or Color3.fromRGB(68, 76, 88) })
		chk.Text = paramTbl.enabled and "x" or ""
		lbl.Text = string.format("%s: %.1f", label, paramTbl.value)
	end
	local function updateFromX(px)
		local pct = math.clamp((px - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local raw = minVal + pct * (maxVal - minVal)
		paramTbl.value = math.floor(raw * 10 + 0.5) / 10
		sync()
		if onChangeFn then onChangeFn() end
	end
	addConn(chk.MouseButton1Click:Connect(function()
		paramTbl.enabled = not paramTbl.enabled
		sync()
		if onToggleFn then onToggleFn(paramTbl.enabled) end
	end))
	addConn(track.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			updateFromX(inp.Position.X)
		end
	end))
	addConn(UserInputService.InputChanged:Connect(function(inp)
		if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
			updateFromX(inp.Position.X)
		end
	end))
	addConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end))
	table.insert(S.sliderSyncs, sync)
	sync()
	return wrap
end
-- physics helpers
local function getChar(plr)
	plr = plr or localPlayer
	return plr and plr.Character
end
local function getRoot(char)
	return char and char:FindFirstChild("HumanoidRootPart")
end
local function getHum(char)
	return char and char:FindFirstChildOfClass("Humanoid")
end
local function getParam(tbl)
	return tbl.enabled and tbl.value or tbl.default
end
local function getBangAnimIds(myHum)
	if myHum and myHum.RigType == Enum.HumanoidRigType.R15 then
		return { BANG_ANIM_R15 }
	end
	return { BANG_ANIMS_R6[1] }
end
-- resolve hug / face hug animation list by rig type
local function getWeldModeAnimIds(mode, myHum)
	local isR15 = myHum and myHum.RigType == Enum.HumanoidRigType.R15
	if mode == "hug" then
		return isR15 and HUG_ANIMS_R15 or HUG_ANIMS_R6
	elseif mode == "face hug" then
		return isR15 and FACE_HUG_ANIMS_R15 or HUG_ANIMS_R6
	end
	return nil
end
local function zeroVelocity(char)
	if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then
			p.AssemblyLinearVelocity = Vector3.zero
			p.AssemblyAngularVelocity = Vector3.zero
			p.Velocity = Vector3.zero
			p.RotVelocity = Vector3.zero
		end
	end
end
-- match assembly linear velocity during weld to remove step jitter
local function matchAnchorVelocity(root, anchorPart)
	if not root then return end
	local vel = Vector3.zero
	if anchorPart and anchorPart.Parent then
		local av = anchorPart.AssemblyLinearVelocity
		if av.Magnitude <= 220 then
			vel = av
		end
	end
	root.AssemblyLinearVelocity = vel
	root.AssemblyAngularVelocity = Vector3.zero
	root.Velocity = vel
	root.RotVelocity = Vector3.zero
end
local function restoreAntiBang(char)
	if not S.antiBangLifted then return end
	S.antiBangLifted = false
	local r = getRoot(char or getChar())
	if r then
		r.CFrame = r.CFrame - Vector3.new(0, S.antiBangOffset, 0)
		r.AssemblyLinearVelocity = S.antiBangVel
	end
end
local function setBuiltinAntiVoid(enabled)
	if enabled then
		if S.origFallenHeight == nil then
			pcall(function()
				S.origFallenHeight = Workspace.FallenPartsDestroyHeight
			end)
		end
		pcall(function()
			Workspace.FallenPartsDestroyHeight = -50000
		end)
	elseif S.origFallenHeight ~= nil then
		local orig = S.origFallenHeight
		S.origFallenHeight = nil
		pcall(function()
			Workspace.FallenPartsDestroyHeight = orig
		end)
	end
end
local function builtinAntiVoidReturn(char)
	local c = char or getChar()
	local r = getRoot(c)
	if r and r.Position.Y < -120 then
		r.CFrame = S.csyncRealCF or S.csyncOriginCF or S.savedPos or CFrame.new(0, 30, 0)
		zeroVelocity(c)
	end
end
local function restoreCsync(char)
	if not S.csyncApplied then return end
	S.csyncApplied = false
	local c = char or getChar()
	local r = getRoot(c)
	if r and S.csyncRealCF then
		r.CFrame = S.csyncRealCF
		r.AssemblyLinearVelocity = S.csyncRealVel
		r.AssemblyAngularVelocity = Vector3.zero
	end
end
local function getWeldAnchor(mode, tChar, tRoot, tHead)
	if HEAD_ANCHOR_MODES[mode] then
		local head = tHead or (tChar and tChar:FindFirstChild("Head"))
		if head and head:IsA("BasePart") then
			return head
		end
	end
	return tRoot
end
-- cached rep root binding without per-frame nil flapping
local function setRepRoot(root, targetPart)
	if not root or not sethiddenproperty then return false end
	S.lastRoot = root
	if not targetPart then
		if S.repRootBound ~= nil or S.repRootDesired ~= nil then
			pcall(function()
				if InstanceHandle then
					sethiddenproperty(root, "PhysicsRepRootRef", nil)
				end
			end)
			pcall(function()
				sethiddenproperty(root, "PhysicsRepRootPart", nil)
			end)
			S.repRootRoot = nil
			S.repRootDesired = nil
			S.repRootBound = nil
		end
		return true
	end
	if S.repRootRoot == root and S.repRootDesired == targetPart and S.repRootBound and S.repRootBound.Parent then
		if not gethiddenproperty then
			return true
		end
		local okGet, cur = pcall(gethiddenproperty, root, "PhysicsRepRootPart")
		if okGet and cur == S.repRootBound then
			return true
		end
	end
	local okRef = pcall(function()
		if InstanceHandle then
			sethiddenproperty(root, "PhysicsRepRootRef", InstanceHandle.new(targetPart))
		end
	end)
	local okPart = pcall(function()
		sethiddenproperty(root, "PhysicsRepRootPart", targetPart)
	end)
	local boundPart = targetPart
	if gethiddenproperty then
		local okGet, cur = pcall(gethiddenproperty, root, "PhysicsRepRootPart")
		if okGet then
			if cur == nil then
				local fallback = targetPart:GetRootPart()
				if fallback and fallback ~= targetPart then
					pcall(function()
						if InstanceHandle then
							sethiddenproperty(root, "PhysicsRepRootRef", InstanceHandle.new(fallback))
						end
					end)
					pcall(function()
						sethiddenproperty(root, "PhysicsRepRootPart", fallback)
					end)
					boundPart = fallback
				else
					boundPart = nil
				end
			else
				boundPart = cur
			end
		end
	end
	S.repRootRoot = root
	S.repRootDesired = targetPart
	S.repRootBound = boundPart
	return okRef or okPart
end
local function setSelfCollision(enabled)
	local char = getChar()
	if not char then return end
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") then
			if not enabled then
				if S.origPartCollide[p] == nil then
					S.origPartCollide[p] = p.CanCollide
				end
				if p.CanCollide then
					p.CanCollide = false
				end
			elseif S.origPartCollide[p] ~= nil then
				p.CanCollide = S.origPartCollide[p]
				S.origPartCollide[p] = nil
			end
		end
	end
	if enabled then table.clear(S.origPartCollide) end
end
local function setOtherPlayersCollision(enabled)
	if enabled then
		for p, orig in pairs(S.otherPlayerCollide) do
			if p and p.Parent then
				p.CanCollide = orig
			end
			S.otherPlayerCollide[p] = nil
		end
		table.clear(S.otherPlayerCollide)
		return
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer then
			local c = plr.Character
			if c then
				for _, p in ipairs(c:GetDescendants()) do
					if p:IsA("BasePart") then
						if S.otherPlayerCollide[p] == nil then
							S.otherPlayerCollide[p] = p.CanCollide
						end
						if p.CanCollide then
							p.CanCollide = false
						end
					end
				end
			end
		end
	end
end
local function stopCopiedAnims()
	for id, tr in pairs(S.copiedTracks) do
		pcall(function()
			tr:Stop(0)
			tr:Destroy()
		end)
		S.copiedTracks[id] = nil
	end
	table.clear(S.copiedTracks)
end
local function stopWeldAnim()
	for id, tr in pairs(S.weldAnimTracks) do
		pcall(function()
			tr:Stop(0)
			tr:Destroy()
		end)
		S.weldAnimTracks[id] = nil
	end
	table.clear(S.weldAnimTracks)
	S.weldAnimIds = nil
end
local function restoreHumanoidControl(hum)
	if not hum then return end
	hum.Sit = false
	hum.PlatformStand = false
	hum.AutoRotate = true
	for _, st in ipairs(DISABLED_STATES) do
		hum:SetStateEnabled(st, true)
	end
	hum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
	hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
	hum:SetStateEnabled(Enum.HumanoidStateType.Running, true)
	hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
	local curState = hum:GetState()
	if curState == Enum.HumanoidStateType.Physics
		or curState == Enum.HumanoidStateType.Seated
		or curState == Enum.HumanoidStateType.FallingDown
		or curState == Enum.HumanoidStateType.Ragdoll
		or curState == Enum.HumanoidStateType.PlatformStanding then
		hum:ChangeState(Enum.HumanoidStateType.GettingUp)
	end
end
local function saveOrigin()
	local r = getRoot(getChar())
	if r and not S.originCFrame then
		S.originCFrame = r.CFrame
	end
end
local function returnToOrigin(clearAfter)
	local char = getChar()
	local r = getRoot(char)
	local hum = getHum(char)
	setRepRoot(r or S.lastRoot, nil)
	if not S.toggles.noclip then setSelfCollision(true) end
	restoreHumanoidControl(hum)
	S.weldWasSit = false
	if char then zeroVelocity(char) end
	if r and S.originCFrame then
		S.returnLockCF = S.originCFrame
		S.returnLockUntil = os.clock() + 0.16
		r.CFrame = S.originCFrame
		zeroVelocity(char)
	end
	if clearAfter then
		S.originCFrame = nil
	end
end
-- target resolution
local function findMatchingPlayers(query)
	local list = {}
	local q = string.lower(query or "")
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer then
			if q == "" or string.find(string.lower(p.Name), q, 1, true) or string.find(string.lower(p.DisplayName), q, 1, true) then
				table.insert(list, p)
			end
		end
	end
	return list
end
local function findPlayer(query)
	if not query or query == "" then return nil end
	local q = string.lower(query)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer then
			if string.lower(p.Name) == q or string.lower(p.DisplayName) == q then
				return p
			end
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer then
			if string.find(string.lower(p.Name), q, 1, true)
				or string.find(string.lower(p.DisplayName), q, 1, true) then
				return p
			end
		end
	end
	return nil
end
local function getNearestPlayer()
	local myRoot = getRoot(getChar())
	if not myRoot then return nil end
	local best, bestDist = nil, math.huge
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and not S.whitelist[p.UserId] then
			local r = getRoot(getChar(p))
			local h = getHum(getChar(p))
			if r and h and h.Health > 0 then
				local d = (r.Position - myRoot.Position).Magnitude
				if d < bestDist then
					bestDist = d
					best = p
				end
			end
		end
	end
	return best
end
function Fns.refreshActivePill()
	if not UI.activePill then return end
	local txt = nil
	if S.weldActive then
		txt = S.weldMode .. " [Z]"
	elseif S.toggles.loopFling then
		txt = "loop fling [Z]"
	elseif S.toggles.velFling then
		txt = "vel fling [Z]"
	elseif S.toggles.follow then
		txt = "follow [Z]"
	elseif S.quickActive then
		txt = "quick active [Z]"
	end
	if txt then
		UI.activePill.Text = txt
		UI.activePill.Visible = true
	else
		UI.activePill.Visible = false
	end
end
function Fns.refreshTargetUI()
	local plr = S.target
	if plr and plr.Parent == Players then
		if UI.statusDot then tween(UI.statusDot, 0.15, { BackgroundColor3 = BASE.active }) end
		if UI.queryBox and not UI.queryBox:IsFocused() then
			UI.queryBox.Text = plr.Name
		end
		if UI.infoName then
			UI.infoName.Text = string.format("target: %s (@%s)", plr.DisplayName, plr.Name)
		end
		if UI.wlBtn then
			local listed = S.whitelist[plr.UserId] == true
			UI.wlBtn.Text = listed and "wl: on" or "wl: off"
			UI.wlBtn:SetAttribute("IsOn", listed)
			tween(UI.wlBtn, 0.14, { BackgroundColor3 = listed and BASE.active or BASE.navBtn })
		end
	else
		if UI.statusDot then tween(UI.statusDot, 0.15, { BackgroundColor3 = BASE.danger }) end
		if UI.infoName then UI.infoName.Text = "target: none" end
		if UI.infoStats then UI.infoStats.Text = "hp: -- | dist: -- | speed: --" end
		if UI.wlBtn then
			UI.wlBtn.Text = "wl: off"
			UI.wlBtn:SetAttribute("IsOn", false)
			tween(UI.wlBtn, 0.14, { BackgroundColor3 = BASE.navBtn })
		end
	end
	Fns.refreshActivePill()
end
function Fns.setTarget(plr)
	S.target = plr
	if UI.queryBox then
		UI.queryBox.Text = plr and plr.Name or ""
	end
	Fns.refreshTargetUI()
end
-- notify and rollback
function Fns.notify(msg, dur)
	if not UI.notifyLbl then return end
	UI.notifyLbl.Text = msg
	UI.notifyBox.Position = UDim2.new(0.5, -145, 0, -32)
	UI.notifyBox.Visible = true
	tween(UI.notifyBox, 0.2, { Position = UDim2.new(0.5, -145, 0, 14) })
	local stamp = os.clock()
	S.notifyStamp = stamp
	task.delay(dur or 3, function()
		if S.alive and S.notifyStamp == stamp and UI.notifyBox then
			tween(UI.notifyBox, 0.18, { Position = UDim2.new(0.5, -145, 0, -32) })
			task.delay(0.19, function()
				if S.alive and S.notifyStamp == stamp and UI.notifyBox then
					UI.notifyBox.Visible = false
				end
			end)
		end
	end)
end
function Fns.stopWeld(returnOrigin)
	if not S.weldActive then return end
	local wasFreeRoam = FREE_ROAM_MODES[S.weldMode] == true
	S.weldActive = false
	S.weldWasSit = false
	S.weldMode = "attach"
	S.weldAnchor = nil
	S.weldRelCF = nil
	S.weldLastClock = nil
	S.auraReturnCF = nil
	local char = getChar()
	local r = getRoot(char)
	setRepRoot(r or S.lastRoot, nil)
	stopWeldAnim()
	if not S.toggles.copyAnims then
		stopCopiedAnims()
	end
	restoreHumanoidControl(getHum(char))
	if not S.toggles.noclip then setSelfCollision(true) end
	zeroVelocity(char)
	if returnOrigin and not wasFreeRoam then
		returnToOrigin(true)
	else
		S.originCFrame = nil
	end
	Fns.refreshAllButtons()
	Fns.refreshActivePill()
end
function Fns.turnOffQuickAndTargetActions()
	Fns.stopWeld(true)
	S.toggles.loopFling = false
	S.toggles.velFling = false
	S.toggles.clickFling = false
	S.toggles.view = false
	S.toggles.lookAt = false
	S.toggles.follow = false
	S.toggles.copyAnims = false
	S.toggles.espBox = false
	stopWeldAnim()
	stopCopiedAnims()
	local hum = getHum(getChar())
	if hum and Workspace.CurrentCamera then
		Workspace.CurrentCamera.CameraSubject = hum
	end
	if S.espHighlight then S.espHighlight:Destroy() S.espHighlight = nil end
	if S.quickTpReturnCF then
		local r = getRoot(getChar())
		if r then
			r.CFrame = S.quickTpReturnCF
			zeroVelocity(getChar())
		end
		S.quickTpReturnCF = nil
	end
	S.quickActive = false
	Fns.refreshAllButtons()
	Fns.refreshActivePill()
end
-- avatar rig switcher via AvatarEditorService
if AvatarEditorService then
	pcall(function()
		addConn(AvatarEditorService.PromptSaveAvatarCompleted:Connect(function(result)
			if not S.rigSwitchPending then return end
			S.rigSwitchPending = false
			if result == Enum.AvatarPromptResult.Success then
				Fns.turnOffQuickAndTargetActions()
				restoreAntiBang()
				restoreCsync()
				local char = getChar()
				local root = getRoot(char)
				if root then
					S.rigReturnCF = root.CFrame
				end
				local hum = getHum(char)
				if hum and hum.Health > 0 then
					hum.Health = 0
				elseif char then
					char:BreakJoints()
				end
				Fns.notify("rig saved, respawning...", 2)
			else
				S.rigReturnCF = nil
				S.rigTargetCheck = nil
				Fns.notify("rig switch not supported or cancelled", 2)
			end
		end))
	end)
end
local function requestRigSwitch()
	if S.rigSwitchPending then
		Fns.notify("confirm rig prompt first", 1.8)
		return
	end
	if not AvatarEditorService then
		Fns.notify("rig switch not supported in this game", 2)
		return
	end
	local char = getChar()
	local hum = getHum(char)
	local root = getRoot(char)
	if not char or not hum or hum.Health <= 0 then
		Fns.notify("no alive humanoid", 2)
		return
	end
	local targetRig = (hum.RigType == Enum.HumanoidRigType.R6)
		and Enum.HumanoidRigType.R15
		or Enum.HumanoidRigType.R6
	local desc = nil
	local okDesc, fetched = pcall(function()
		return Players:GetHumanoidDescriptionFromUserId(localPlayer.UserId)
	end)
	if okDesc and fetched then
		desc = fetched
	else
		local okApp, appDesc = pcall(function()
			return hum:GetAppliedDescription()
		end)
		if okApp and appDesc then
			desc = appDesc
		end
	end
	if not desc then
		Fns.notify("rig switch not supported in this game", 2)
		return
	end
	S.rigSwitchPending = true
	S.rigReturnCF = root and root.CFrame or nil
	S.rigTargetCheck = targetRig
	local okPrompt = pcall(function()
		AvatarEditorService:PromptSaveAvatar(desc, targetRig)
	end)
	if not okPrompt then
		S.rigSwitchPending = false
		S.rigReturnCF = nil
		S.rigTargetCheck = nil
		pcall(function() desc:Destroy() end)
		Fns.notify("rig switch not supported in this game", 2)
	end
end
-- continuous phase advance for jitter-free motion
local function advanceWeldPhase()
	local now = os.clock()
	local dt = S.weldLastClock and math.min(now - S.weldLastClock, 0.05) or 0
	S.weldLastClock = now
	S.weldPhase = S.weldPhase + dt * 5 * S.weldParams.speed
end
-- weld and fling math
local function computeWeldCFrame(mode, targetChar, tRoot, tHead)
	local d = S.weldParams.dist
	local dOff = d - 3
	local h = S.weldParams.height
	local p = S.weldPhase * (S.weldMods.reverse and -1 or 1)
	local base = tRoot.CFrame
	local headCF = (tHead and tHead.CFrame) or (base * CFrame.new(0, 1.5, 0))
	local myHum = getHum(getChar())
	local isR15 = myHum and myHum.RigType == Enum.HumanoidRigType.R15
	if mode == "attach" then
		return base * CFrame.new(0, h, dOff)
	elseif mode == "head sit" then
		return headCF * CFrame.new(0, 1.15 + h, dOff)
	elseif mode == "shoulder" then
		return base * CFrame.new(1.55 + dOff * 0.4, 1.45 + h, 0.1)
	elseif mode == "backpack" then
		return base * CFrame.new(0, 0.5 + h, 1.15 + dOff * 0.4) * CFrame.Angles(0, math.pi, 0)
	elseif mode == "cling" then
		return base * CFrame.new(0, h, -(1.1 + dOff * 0.4)) * CFrame.Angles(0, math.pi, 0)
	elseif mode == "ride" then
		return base * CFrame.new(0, 2.6 + h, dOff * 0.3)
	elseif mode == "hug" then
		-- bake dist 4.50 offset for r15 without height override
		local offD = isR15 and (dOff + 1.5) or dOff
		return base * CFrame.new(0, h, -(1.0 + offD * 0.4)) * CFrame.Angles(0, math.pi, 0)
	elseif mode == "piggyback" then
		return base * CFrame.new(0, 0.75 + h, 1.1 + dOff * 0.4)
	elseif mode == "stand on" then
		return headCF * CFrame.new(0, 2.7 + h, dOff * 0.25)
	elseif mode == "face hug" then
		-- bake dist 4.50 and height -0.75 offsets for r15
		local offD = isR15 and (dOff + 1.5) or dOff
		local offH = isR15 and (h - 0.75) or h
		return headCF * CFrame.new(0, -0.1 + offH, -(0.95 + offD * 0.3)) * CFrame.Angles(0, math.pi, 0)
	elseif mode == "under" then
		return base * CFrame.new(0, -3.1 + h, dOff * 0.3) * CFrame.Angles(math.pi, 0, 0)
	elseif mode == "carry" then
		return base * CFrame.new(-(1.55 + dOff * 0.3), 1.3 + h, 0) * CFrame.Angles(0, 0, math.rad(85))
	elseif mode == "mirror" then
		return base * CFrame.new(d, h, 0)
	elseif mode == "carpet" then
		local tHum = targetChar and getHum(targetChar)
		local feetY
		if tHum and tHum.RigType == Enum.HumanoidRigType.R15 and tHum.HipHeight > 0 then
			feetY = tRoot.Position.Y - tHum.HipHeight - tRoot.Size.Y * 0.5
		else
			local hip = tHum and tHum.HipHeight or 0
			feetY = tRoot.Position.Y - (tRoot.Size.Y * 0.5 + 2) - hip
		end
		local pos = Vector3.new(tRoot.Position.X, feetY + 0.55 + h, tRoot.Position.Z)
		return CFrame.new(pos) * CFrame.Angles(0, S.carpetYaw, 0) * CFrame.new(0, 0, dOff) * CFrame.Angles(math.rad(90), 0, 0)
	elseif mode == "bang" then
		local thrust = S.bangAnimate and 0 or (math.sin(p * 4) * (0.85 + dOff * 0.2))
		return base * CFrame.new(0, -0.2 + h, 1.15 + dOff * 0.3 + thrust) * CFrame.Angles(math.rad(10), 0, 0)
	elseif mode == "doggy" then
		local thrust = S.bangAnimate and 0 or (math.sin(p * 4) * (0.85 + dOff * 0.2))
		return base * CFrame.new(0, -0.5 + h, 1.4 + dOff * 0.3 + thrust) * CFrame.Angles(math.rad(-25), 0, 0)
	elseif mode == "reverse bang" then
		local thrust = S.bangAnimate and 0 or (math.sin(p * 4) * (0.85 + dOff * 0.2))
		return base * CFrame.new(0, -0.2 + h, 1.15 + dOff * 0.3 + thrust) * CFrame.Angles(0, math.pi, 0)
	elseif mode == "head bang" then
		local thrust = S.bangAnimate and 0 or (math.sin(p * 4) * (0.75 + dOff * 0.15))
		return headCF * CFrame.new(0, h, -(0.85 + dOff * 0.2) + thrust) * CFrame.Angles(0, math.pi, 0) * CFrame.Angles(math.rad(15), 0, 0)
	elseif mode == "stepbro" then
		local thrust = S.bangAnimate and 0 or (math.sin(p * 4.5) * (0.7 + dOff * 0.15))
		return base * CFrame.new(0, -0.75 + h, 1.0 + dOff * 0.2 + thrust) * CFrame.Angles(math.rad(-25), 0, 0)
	elseif mode == "sit bang" then
		local thrust = S.bangAnimate and 0 or (math.sin(p * 4) * (0.7 + dOff * 0.15))
		return base * CFrame.new(0, -0.15 + h, -(0.85 + dOff * 0.2) + thrust) * CFrame.Angles(0, math.pi, 0)
	elseif mode == "orbit" then
		return CFrame.new(tRoot.Position + Vector3.new(math.cos(p) * d, h, math.sin(p) * d), tRoot.Position)
	elseif mode == "vertical orbit" then
		return CFrame.new(tRoot.Position + Vector3.new(0, h + math.sin(p) * d, math.cos(p) * d), tRoot.Position)
	elseif mode == "figure 8" then
		return CFrame.new(tRoot.Position + Vector3.new(math.sin(p) * (d + 0.5), h, math.sin(p * 2) * (d * 0.7)), tRoot.Position)
	elseif mode == "spiral" then
		return CFrame.new(tRoot.Position + Vector3.new(math.cos(p) * d, h + math.sin(p * 0.5) * d, math.sin(p) * d), tRoot.Position)
	elseif mode == "swarm" then
		return CFrame.new(tRoot.Position + Vector3.new(math.cos(p * 1.7) * d, h + math.sin(p * 2.3) * (d * 0.7), math.sin(p * 1.3) * d), tRoot.Position)
	elseif mode == "halo" then
		return CFrame.new(tRoot.Position + Vector3.new(math.cos(p) * math.max(1.2, d * 0.7), 4 + h, math.sin(p) * math.max(1.2, d * 0.7)), tRoot.Position)
	elseif mode == "tornado" then
		local ry = math.sin(p * 0.8) * 3.2
		return CFrame.new(tRoot.Position + Vector3.new(math.cos(p * 2.2) * d, h + ry, math.sin(p * 2.2) * d), tRoot.Position) * CFrame.Angles(0, p * 3, 0)
	elseif mode == "helicopter" then
		return headCF * CFrame.new(0, 2.2 + h, 0) * CFrame.Angles(math.rad(90), p * 4, 0)
	elseif mode == "eclipse" then
		return CFrame.new(tRoot.Position + Vector3.new(math.cos(p) * d, h + math.cos(p) * 1.5, math.sin(p) * d), tRoot.Position)
	elseif mode == "jitter" then
		return base * CFrame.new(S.weldRandVec.X, h + S.weldRandVec.Y, S.weldRandVec.Z)
	elseif mode == "bounce" then
		return base * CFrame.new(0, h + math.abs(math.sin(p * 1.5)) * math.max(1.5, d * 1.5), dOff * 0.3)
	elseif mode == "ragdoll spin" then
		return base * CFrame.new(0, h, dOff * 0.3) * CFrame.Angles(p * 3, p * 4, p * 2)
	elseif mode == "pinball" then
		local v = Vector3.new(math.cos(p * 4) * d, h + math.sin(p * 3) * (d * 0.6), math.sin(p * 4) * d)
		return base * CFrame.new(v) * CFrame.Angles(p * 5, p * 3, 0)
	elseif mode == "fling spin" then
		return base * CFrame.new(0, h, dOff * 0.25) * CFrame.Angles(0, p * 12, 0)
	elseif mode == "bodyblock" then
		local vel = Vector3.new(tRoot.AssemblyLinearVelocity.X, 0, tRoot.AssemblyLinearVelocity.Z)
		local frontD = math.max(1.3, d * 0.65)
		if vel.Magnitude > 1 then
			local pos = tRoot.Position + vel.Unit * frontD + Vector3.new(0, h, 0)
			return CFrame.lookAt(pos, Vector3.new(tRoot.Position.X, pos.Y, tRoot.Position.Z))
		end
		return base * CFrame.new(0, h, -frontD) * CFrame.Angles(0, math.pi, 0)
	elseif mode == "camera block" then
		return headCF * CFrame.new(0, h, -math.max(1.1, d * 0.55)) * CFrame.Angles(0, math.pi, 0)
	elseif mode == "ground drag" then
		return base * CFrame.new(0, -2.1 + h, 1.8 + dOff * 0.4) * CFrame.Angles(math.rad(-85), 0, 0)
	elseif mode == "flashbang" then
		return headCF * CFrame.new(S.weldRandVec.X, h + S.weldRandVec.Y, S.weldRandVec.Z) * CFrame.Angles(S.weldRandAng.X, S.weldRandAng.Y, S.weldRandAng.Z)
	elseif mode == "seizure" then
		return base * CFrame.new(S.weldRandVec.X, h + S.weldRandVec.Y, S.weldRandVec.Z) * CFrame.Angles(S.weldRandAng.X, S.weldRandAng.Y, S.weldRandAng.Z)
	elseif mode == "mosquito" then
		local r = math.max(1.0, d * 0.45)
		local off = Vector3.new(math.cos(p * 6) * r, 0.3 + h + math.sin(p * 9) * 0.7, math.sin(p * 7) * r)
		return CFrame.lookAt(headCF.Position + off, headCF.Position)
	elseif mode == "stalker" then
		local pos = (base * CFrame.new(-1.1, 0.2 + h, math.max(1.8, d))).Position
		return CFrame.lookAt(pos, Vector3.new(tRoot.Position.X, pos.Y, tRoot.Position.Z))
	end
	return base
end
local function applyWeldModifiers(cf, tRoot)
	if S.weldMods.stare then
		cf = CFrame.lookAt(cf.Position, Vector3.new(tRoot.Position.X, cf.Position.Y, tRoot.Position.Z))
	end
	if S.weldMods.reverse then cf = cf * CFrame.Angles(0, math.pi, 0) end
	if S.weldMods.spin then cf = cf * CFrame.Angles(0, S.weldPhase * 4, 0) end
	if S.weldMods.flip then cf = cf * CFrame.Angles(0, 0, math.pi) end
	if S.weldMods.shake then cf = cf * CFrame.new(S.weldShakeVec) end
	return cf
end
-- sync weld cframe immediately to live target root or head
local function syncWeldFrame(isHeartbeat)
	if not S.alive or not S.weldActive or NO_TARGET_MODES[S.weldMode] then return end
	if not S.target or S.target.Parent ~= Players then return end
	local char = getChar()
	local myRoot = getRoot(char)
	local myHum = getHum(char)
	local tChar = getChar(S.target)
	local tRoot = getRoot(tChar)
	if not myRoot or not myHum or not tChar or not tRoot then return end
	local tHead = tChar:FindFirstChild("Head")
	local anchorPart = getWeldAnchor(S.weldMode, tChar, tRoot, tHead)
	advanceWeldPhase()
	if isHeartbeat then
		local d = S.weldParams.dist
		if S.weldMode == "jitter" then
			local r = math.max(0.6, d * 0.6)
			S.weldRandVec = Vector3.new((math.random() - 0.5) * r * 2, (math.random() - 0.5) * r, (math.random() - 0.5) * r * 2)
		elseif S.weldMode == "flashbang" then
			local r = math.max(1.2, d * 0.5)
			local a = math.random() * math.pi * 2
			S.weldRandVec = Vector3.new(math.cos(a) * r, (math.random() - 0.5) * 1.5, math.sin(a) * r)
			S.weldRandAng = Vector3.new(math.random() * 6, math.random() * 6, math.random() * 6)
		elseif S.weldMode == "seizure" then
			S.weldRandVec = Vector3.new((math.random() - 0.5) * 1.4, (math.random() - 0.5) * 1.4, (math.random() - 0.5) * 1.4)
			S.weldRandAng = Vector3.new(math.random() * 6, math.random() * 6, math.random() * 6)
		end
		if S.weldMods.shake then
			S.weldShakeVec = Vector3.new((math.random() - 0.5) * 0.4, (math.random() - 0.5) * 0.4, (math.random() - 0.5) * 0.4)
		end
	end
	saveOrigin()
	setRepRoot(myRoot, anchorPart)
	local cf = computeWeldCFrame(S.weldMode, tChar, tRoot, tHead)
	cf = applyWeldModifiers(cf, tRoot)
	S.weldAnchor = anchorPart
	S.weldRelCF = anchorPart.CFrame:ToObjectSpace(cf)
	myRoot.CFrame = cf
	matchAnchorVelocity(myRoot, anchorPart)
end
local function applyFling(targetPlr, kind)
	if not targetPlr then return end
	local tRoot = getRoot(getChar(targetPlr))
	local myChar = getChar()
	local myRoot = getRoot(myChar)
	local myHum = getHum(myChar)
	if not tRoot or not myRoot or not myHum then return end
	restoreAntiBang(myChar)
	restoreCsync(myChar)
	saveOrigin()
	setSelfCollision(false)
	local power = 95000
	if kind == "sky" then power = 250000
	elseif kind == "void" then power = -250000
	elseif kind == "push" then power = 140000 end
	task.spawn(function()
		local t0 = os.clock()
		local dur = (kind == "push") and 0.45 or 0.9
		while S.alive and os.clock() - t0 < dur and targetPlr.Parent == Players do
			local tr = getRoot(getChar(targetPlr))
			local mr = getRoot(getChar())
			if not tr or not mr then break end
			setRepRoot(mr, tr)
			mr.CFrame = tr.CFrame * CFrame.new(0, 0, (kind == "push") and -1.2 or 0)
			local vel
			if kind == "push" then
				vel = tr.CFrame.LookVector * -power
			else
				vel = Vector3.new(0, power, 0)
			end
			mr.AssemblyLinearVelocity = vel
			mr.Velocity = vel
			mr.AssemblyAngularVelocity = Vector3.zero
			mr.RotVelocity = Vector3.zero
			RunService.Heartbeat:Wait()
		end
		setRepRoot(getRoot(getChar()) or S.lastRoot, nil)
		if not S.toggles.noclip and not S.weldActive then setSelfCollision(true) end
		if not S.weldActive then returnToOrigin(true) end
	end)
end
local function teleportToTarget(offsetCF)
	if not S.target then return end
	local tr = getRoot(getChar(S.target))
	local mr = getRoot(getChar())
	if tr and mr then
		restoreAntiBang()
		restoreCsync()
		zeroVelocity(getChar())
		mr.CFrame = tr.CFrame * offsetCF
	end
end
local function startWeld(mode)
	if not NO_TARGET_MODES[mode] and not S.target then
		local near = getNearestPlayer()
		if near then
			Fns.setTarget(near)
			Fns.notify("auto target: " .. near.Name, 1.5)
		else
			Fns.notify("select a target first", 2)
			return
		end
	end
	if S.weldActive and S.weldMode == mode then
		Fns.stopWeld(true)
		return
	end
	if S.weldActive and S.weldMode == "mirror" and mode ~= "mirror" and not S.toggles.copyAnims then
		stopCopiedAnims()
	end
	stopWeldAnim()
	restoreAntiBang()
	restoreCsync()
	S.returnLockCF = nil
	S.weldMode = mode
	S.weldActive = true
	S.weldWasSit = false
	S.weldAnchor = nil
	S.weldRelCF = nil
	S.weldLastClock = os.clock()
	S.repRootDesired = nil
	S.repRootBound = nil
	S.flingAllIdx = 1
	S.flingAllNext = 0
	S.auraReturnCF = nil
	local myChar = getChar()
	local myRoot = getRoot(myChar)
	if mode == "carpet" then
		S.weldAnimIds = nil
		if myRoot then
			local _, y, _ = myRoot.CFrame:ToEulerAnglesYXZ()
			S.carpetYaw = y
		else
			S.carpetYaw = 0
		end
	elseif mode == "hug" or mode == "face hug" then
		S.weldAnimIds = getWeldModeAnimIds(mode, getHum(myChar))
	else
		S.weldAnimIds = nil
	end
	if not FREE_ROAM_MODES[mode] then
		saveOrigin()
		local tChar = S.target and getChar(S.target)
		local tRoot = getRoot(tChar)
		local tHead = tChar and tChar:FindFirstChild("Head")
		local anchorPart = getWeldAnchor(mode, tChar, tRoot, tHead)
		if myRoot and anchorPart then
			S.weldAnchor = anchorPart
			setRepRoot(myRoot, anchorPart)
		end
	else
		S.originCFrame = nil
	end
	if not S.weldMods.collide then
		setSelfCollision(false)
	end
	Fns.refreshAllButtons()
	Fns.refreshActivePill()
end
-- self helpers
local function applyMovementStats()
	local hum = getHum(getChar())
	if not hum then return end
	if not S.origDefaults then
		S.origDefaults = {
			WalkSpeed = hum.WalkSpeed,
			JumpPower = hum.JumpPower,
			HipHeight = hum.HipHeight,
		}
	end
	if S.moveParams.walkspeed.enabled then
		hum.WalkSpeed = S.moveParams.walkspeed.value
	end
	if S.moveParams.jumppower.enabled then
		hum.UseJumpPower = true
		hum.JumpPower = S.moveParams.jumppower.value
	end
	if S.moveParams.hipheight.enabled then
		hum.HipHeight = S.moveParams.hipheight.value
	end
end
local function resetAllSelf()
	for k, _ in pairs(S.toggles) do
		if k ~= "actionEsp" and k ~= "antiAfk" and k ~= "respawnPos" and k ~= "antiBang" and k ~= "antiBangCsync" and k ~= "usefulAntiFling" then
			S.toggles[k] = false
		end
	end
	for _, p in pairs(S.moveParams) do
		p.enabled = false
		p.value = p.default
	end
	local char = getChar()
	local r = getRoot(char)
	local hum = getHum(char)
	if r then r.Anchored = false end
	if hum and S.origDefaults then
		hum.WalkSpeed = S.origDefaults.WalkSpeed
		hum.JumpPower = S.origDefaults.JumpPower
		hum.HipHeight = S.origDefaults.HipHeight
	end
	if hum then
		local anim = hum:FindFirstChildOfClass("Animator")
		if anim then
			for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
				pcall(function() tr:AdjustSpeed(1) end)
			end
		end
	end
	setSelfCollision(true)
	zeroVelocity(char)
	Fns.refreshAllButtons()
	Fns.syncSliders()
	Fns.refreshActivePill()
end
-- action esp
local function clearEspEntries()
	for plr, entry in pairs(S.espEntries) do
		if entry.square then entry.square:Destroy() end
		S.espEntries[plr] = nil
	end
end
local function getOrCreateEspEntry(plr)
	if S.espEntries[plr] then return S.espEntries[plr] end
	local square = Instance.new("Frame")
	square.BorderSizePixel = 0
	square.BackgroundColor3 = BASE.imguiBg
	square.BackgroundTransparency = 0.1
	square.Size = UDim2.new(0, 70, 0, 70)
	square.Visible = false
	square.Parent = UI.espOverlay
	addStroke(square, BASE.imguiLine, 1)
	local topBar = Instance.new("Frame")
	topBar.BorderSizePixel = 0
	topBar.BackgroundColor3 = BASE.imguiHead
	topBar.Size = UDim2.new(1, 0, 0, 18)
	topBar.Parent = square
	local nameLbl = Instance.new("TextLabel")
	nameLbl.BackgroundTransparency = 1
	nameLbl.Position = UDim2.new(0, 4, 0, 0)
	nameLbl.Size = UDim2.new(1, -8, 1, 0)
	nameLbl.Font = Enum.Font.SourceSansBold
	nameLbl.TextSize = 12
	nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.TextColor3 = BASE.textWhite
	nameLbl.Text = plr.Name
	nameLbl.Parent = topBar
	local infoLbl = Instance.new("TextLabel")
	infoLbl.BackgroundTransparency = 1
	infoLbl.Position = UDim2.new(0, 4, 0, 20)
	infoLbl.Size = UDim2.new(1, -8, 0, 22)
	infoLbl.Font = Enum.Font.SourceSansSemibold
	infoLbl.TextSize = 11
	infoLbl.TextColor3 = Color3.fromRGB(195, 208, 226)
	infoLbl.Text = "hp 100 | 0m"
	infoLbl.Parent = square
	local arrowBtn = Instance.new("TextButton")
	arrowBtn.BorderSizePixel = 0
	arrowBtn.AutoButtonColor = false
	arrowBtn.BackgroundColor3 = BASE.header
	arrowBtn.Position = UDim2.new(0, 4, 1, -24)
	arrowBtn.Size = UDim2.new(1, -8, 0, 20)
	arrowBtn.Text = ""
	arrowBtn.Parent = square
	local arrowIco = Instance.new("Frame")
	arrowIco.BackgroundTransparency = 1
	arrowIco.Position = UDim2.new(0.5, -8, 0.5, -8)
	arrowIco.Size = UDim2.new(0, 16, 0, 16)
	arrowIco.Parent = arrowBtn
	drawIcon(arrowIco, "arrow", BASE.textWhite)
	addConn(arrowBtn.MouseEnter:Connect(function()
		tween(arrowBtn, 0.12, { BackgroundColor3 = Color3.fromRGB(238, 92, 74) })
	end))
	addConn(arrowBtn.MouseLeave:Connect(function()
		tween(arrowBtn, 0.12, { BackgroundColor3 = BASE.header })
	end))
	addConn(arrowBtn.MouseButton1Click:Connect(function()
		Fns.openWhatToDoFor(plr)
	end))
	local entry = { square = square, infoLbl = infoLbl }
	S.espEntries[plr] = entry
	return entry
end
-- ui construction
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RakbobOpfGui"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = PARENT_GUI
UI.espOverlay = Instance.new("Frame")
UI.espOverlay.BackgroundTransparency = 1
UI.espOverlay.Size = UDim2.new(1, 0, 1, 0)
UI.espOverlay.ZIndex = 1
UI.espOverlay.Parent = screenGui
UI.notifyBox = Instance.new("Frame")
UI.notifyBox.BorderSizePixel = 0
UI.notifyBox.BackgroundColor3 = BASE.header
UI.notifyBox.Position = UDim2.new(0.5, -145, 0, -32)
UI.notifyBox.Size = UDim2.new(0, 290, 0, 28)
UI.notifyBox.Visible = false
UI.notifyBox.ZIndex = 50
UI.notifyBox.Parent = screenGui
UI.notifyLbl = Instance.new("TextLabel")
UI.notifyLbl.BackgroundTransparency = 1
UI.notifyLbl.Size = UDim2.new(1, 0, 1, 0)
UI.notifyLbl.Font = Enum.Font.SourceSansBold
UI.notifyLbl.TextSize = 15
UI.notifyLbl.TextColor3 = BASE.textWhite
UI.notifyLbl.Text = ""
UI.notifyLbl.ZIndex = 51
UI.notifyLbl.Parent = UI.notifyBox
UI.main = Instance.new("Frame")
UI.main.BorderSizePixel = 0
UI.main.BackgroundColor3 = BASE.body
UI.main.Position = UDim2.new(0.5, -252, 0.5, -204)
UI.main.Size = UDim2.new(0, 504, 0, 408)
UI.main.ClipsDescendants = true
UI.main.ZIndex = 10
UI.main.Parent = screenGui
local topTrim = drawRect(UI.main, 0, 0, 504, 4, BASE.topTrim)
topTrim.ZIndex = 12
UI.header = Instance.new("Frame")
UI.header.BorderSizePixel = 0
UI.header.BackgroundColor3 = BASE.header
UI.header.Position = UDim2.new(0, 0, 0, 4)
UI.header.Size = UDim2.new(1, 0, 0, 30)
UI.header.ZIndex = 12
UI.header.Parent = UI.main
local menuBtn = makeButton(UI.header, UDim2.new(0, 6, 0, 4), UDim2.new(0, 24, 0, 22), "", BASE.headerBtn, Color3.fromRGB(238, 92, 74))
menuBtn.ZIndex = 13
local menuIcon = Instance.new("Frame")
menuIcon.BackgroundTransparency = 1
menuIcon.Position = UDim2.new(0, 3, 0, 3)
menuIcon.Size = UDim2.new(0, 18, 0, 16)
menuIcon.ZIndex = 14
menuIcon.Parent = menuBtn
drawIcon(menuIcon, "menu", BASE.textWhite)
UI.headerTitle = Instance.new("TextLabel")
UI.headerTitle.BackgroundTransparency = 1
UI.headerTitle.Position = UDim2.new(0, 38, 0, 0)
UI.headerTitle.Size = UDim2.new(0, 190, 1, 0)
UI.headerTitle.Font = Enum.Font.SourceSansBold
UI.headerTitle.TextSize = 17
UI.headerTitle.TextXAlignment = Enum.TextXAlignment.Left
UI.headerTitle.TextColor3 = BASE.textWhite
UI.headerTitle.Text = "rakbob // weld"
UI.headerTitle.ZIndex = 13
UI.headerTitle.Parent = UI.header
UI.activePill = makeButton(UI.header, UDim2.new(1, -200, 0, 5), UDim2.new(0, 140, 0, 20), "", BASE.topTrim, BASE.navBtn, function()
	Fns.turnOffQuickAndTargetActions()
	Fns.notify("turned off", 1.5)
end)
UI.activePill.Font = Enum.Font.SourceSansBold
UI.activePill.TextSize = 13
UI.activePill.Visible = false
UI.activePill.ZIndex = 13
addCorner(UI.activePill, 0, 4)
local minBtn = makeButton(UI.header, UDim2.new(1, -54, 0, 4), UDim2.new(0, 22, 0, 22), "", BASE.headerBtn, Color3.fromRGB(238, 92, 74))
minBtn.ZIndex = 13
local minIcon = Instance.new("Frame")
minIcon.BackgroundTransparency = 1
minIcon.Position = UDim2.new(0, 3, 0, 3)
minIcon.Size = UDim2.new(0, 16, 0, 16)
minIcon.ZIndex = 14
minIcon.Parent = minBtn
drawIcon(minIcon, "minus", BASE.textWhite)
local closeBtn = makeButton(UI.header, UDim2.new(1, -28, 0, 4), UDim2.new(0, 22, 0, 22), "", BASE.danger, Color3.fromRGB(238, 78, 60))
closeBtn.ZIndex = 13
local closeIcon = Instance.new("Frame")
closeIcon.BackgroundTransparency = 1
closeIcon.Position = UDim2.new(0, 3, 0, 3)
closeIcon.Size = UDim2.new(0, 16, 0, 16)
closeIcon.ZIndex = 14
closeIcon.Parent = closeBtn
drawIcon(closeIcon, "close", BASE.textWhite)
do
	local drag, startPos, startMouse = false, nil, nil
	addConn(UI.header.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			drag = true
			startPos = UI.main.Position
			startMouse = inp.Position
		end
	end))
	addConn(UserInputService.InputChanged:Connect(function(inp)
		if drag and inp.UserInputType == Enum.UserInputType.MouseMovement then
			local d = inp.Position - startMouse
			UI.main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end))
	addConn(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			drag = false
		end
	end))
end
UI.targetBar = Instance.new("Frame")
UI.targetBar.BorderSizePixel = 0
UI.targetBar.BackgroundColor3 = BASE.targetBar
UI.targetBar.Position = UDim2.new(0, 0, 0, 34)
UI.targetBar.Size = UDim2.new(1, 0, 0, 30)
UI.targetBar.ZIndex = 11
UI.targetBar.Parent = UI.main
UI.statusDot = Instance.new("Frame")
UI.statusDot.BorderSizePixel = 0
UI.statusDot.BackgroundColor3 = BASE.danger
UI.statusDot.Position = UDim2.new(0, 8, 0.5, -5)
UI.statusDot.Size = UDim2.new(0, 10, 0, 10)
UI.statusDot.ZIndex = 12
UI.statusDot.Parent = UI.targetBar
addCorner(UI.statusDot, 1, 0)
UI.queryBox = Instance.new("TextBox")
UI.queryBox.BorderSizePixel = 0
UI.queryBox.BackgroundColor3 = BASE.inputBg
UI.queryBox.Position = UDim2.new(0, 24, 0, 4)
UI.queryBox.Size = UDim2.new(0, 210, 0, 22)
UI.queryBox.Font = Enum.Font.SourceSansSemibold
UI.queryBox.TextSize = 14
UI.queryBox.Text = ""
UI.queryBox.PlaceholderText = "target name / display / e+lmb"
UI.queryBox.PlaceholderColor3 = BASE.textMuted
UI.queryBox.TextColor3 = BASE.textDark
UI.queryBox.ClearTextOnFocus = false
UI.queryBox.ZIndex = 12
UI.queryBox.Parent = UI.targetBar
-- live search dropdown
UI.dropFrame = Instance.new("Frame")
UI.dropFrame.BorderSizePixel = 0
UI.dropFrame.BackgroundColor3 = BASE.dropBg
UI.dropFrame.Position = UDim2.new(0, 24, 0, 64)
UI.dropFrame.Size = UDim2.new(0, 230, 0, 0)
UI.dropFrame.Visible = false
UI.dropFrame.ClipsDescendants = true
UI.dropFrame.ZIndex = 35
UI.dropFrame.Parent = UI.main
addStroke(UI.dropFrame, BASE.imguiLine, 1)
local dropLayout = Instance.new("UIListLayout")
dropLayout.Padding = UDim.new(0, 1)
dropLayout.Parent = UI.dropFrame
local function rebuildDropdown()
	for _, ch in ipairs(UI.dropFrame:GetChildren()) do
		if ch:IsA("TextButton") then ch:Destroy() end
	end
	if not UI.queryBox:IsFocused() then
		UI.dropFrame.Visible = false
		return
	end
	local matches = findMatchingPlayers(UI.queryBox.Text)
	if #matches == 0 then
		UI.dropFrame.Visible = false
		return
	end
	local count = math.min(#matches, 6)
	for i = 1, count do
		local plr = matches[i]
		local wl = S.whitelist[plr.UserId]
		local row = makeButton(
			UI.dropFrame,
			UDim2.new(0, 0, 0, 0),
			UDim2.new(1, 0, 0, 23),
			(wl and " [wl] " or " ") .. plr.DisplayName .. " (@" .. plr.Name .. ")",
			BASE.dropBg,
			BASE.dropHover,
			function()
				Fns.setTarget(plr)
				UI.dropFrame.Visible = false
			end
		)
		row.Font = Enum.Font.SourceSansSemibold
		row.TextSize = 13
		row.TextXAlignment = Enum.TextXAlignment.Left
		row.TextTruncate = Enum.TextTruncate.AtEnd
		row.TextColor3 = wl and BASE.active or BASE.textWhite
		row.ZIndex = 36
	end
	UI.dropFrame.Size = UDim2.new(0, 230, 0, count * 24 - 1)
	UI.dropFrame.Visible = true
end
addConn(UI.queryBox.Focused:Connect(rebuildDropdown))
addConn(UI.queryBox:GetPropertyChangedSignal("Text"):Connect(rebuildDropdown))
addConn(UI.queryBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		local plr = findPlayer(UI.queryBox.Text)
		if plr then
			Fns.setTarget(plr)
		elseif UI.queryBox.Text == "" then
			Fns.setTarget(nil)
		end
	end
	task.delay(0.12, function()
		if S.alive and UI.dropFrame then
			UI.dropFrame.Visible = false
		end
	end)
end))
local nearBtn = makeButton(UI.targetBar, UDim2.new(0, 240, 0, 4), UDim2.new(0, 82, 0, 22), "nearest", BASE.navBtn, BASE.navHover, function()
	local plr = getNearestPlayer()
	if plr then
		Fns.setTarget(plr)
	else
		Fns.notify("no alive player", 1.5)
	end
end)
nearBtn.ZIndex = 12
UI.wlBtn = makeButton(UI.targetBar, UDim2.new(0, 327, 0, 4), UDim2.new(0, 84, 0, 22), "wl: off", BASE.navBtn, BASE.navHover, function()
	if not S.target then
		Fns.notify("select a target first", 2)
		return
	end
	local uid = S.target.UserId
	S.whitelist[uid] = not S.whitelist[uid]
	if not S.whitelist[uid] then S.whitelist[uid] = nil end
	Fns.refreshTargetUI()
end)
UI.wlBtn:SetAttribute("OnCol", BASE.active)
UI.wlBtn.ZIndex = 12
local clrBtn = makeButton(UI.targetBar, UDim2.new(0, 416, 0, 4), UDim2.new(0, 80, 0, 22), "clear", BASE.danger, Color3.fromRGB(224, 76, 62), function()
	Fns.setTarget(nil)
	Fns.turnOffQuickAndTargetActions()
end)
clrBtn.ZIndex = 12
UI.navBar = Instance.new("Frame")
UI.navBar.BackgroundTransparency = 1
UI.navBar.Position = UDim2.new(0, 8, 0, 66)
UI.navBar.Size = UDim2.new(1, -16, 0, 42)
UI.navBar.Parent = UI.main
UI.prevBtn = makeButton(UI.navBar, UDim2.new(0, 0, 0, 8), UDim2.new(0, 76, 0, 24), "< prev", BASE.navBtn, BASE.navHover, function()
	local idx = table.find(TAB_ORDER, S.activeTab) or 1
	if idx > 1 then
		Fns.switchTab(TAB_ORDER[idx - 1], -1)
	end
end)
UI.nextBtn = makeButton(UI.navBar, UDim2.new(1, -76, 0, 8), UDim2.new(0, 76, 0, 24), "next >", BASE.navBtn, BASE.navHover, function()
	local idx = table.find(TAB_ORDER, S.activeTab) or 1
	if idx < #TAB_ORDER then
		Fns.switchTab(TAB_ORDER[idx + 1], 1)
	end
end)
UI.navTitle = Instance.new("TextLabel")
UI.navTitle.BackgroundTransparency = 1
UI.navTitle.Position = UDim2.new(0, 82, 0, 1)
UI.navTitle.Size = UDim2.new(1, -164, 0, 22)
UI.navTitle.Font = Enum.Font.SourceSansBold
UI.navTitle.TextSize = 20
UI.navTitle.TextColor3 = BASE.textDark
UI.navTitle.Text = "weld"
UI.navTitle.Parent = UI.navBar
UI.navDesc = Instance.new("TextLabel")
UI.navDesc.BackgroundTransparency = 1
UI.navDesc.Position = UDim2.new(0, 82, 0, 23)
UI.navDesc.Size = UDim2.new(1, -164, 0, 16)
UI.navDesc.Font = Enum.Font.SourceSansItalic
UI.navDesc.TextSize = 14
UI.navDesc.TextColor3 = BASE.textMuted
UI.navDesc.Text = TAB_THEMES.weld.desc
UI.navDesc.Parent = UI.navBar
UI.pageArea = Instance.new("Frame")
UI.pageArea.BackgroundTransparency = 1
UI.pageArea.Position = UDim2.new(0, 8, 0, 112)
UI.pageArea.Size = UDim2.new(1, -16, 0, 288)
UI.pageArea.ClipsDescendants = true
UI.pageArea.Parent = UI.main
UI.pages = {}
for _, tabName in ipairs(TAB_ORDER) do
	local p = Instance.new("Frame")
	p.BackgroundTransparency = 1
	p.Size = UDim2.new(1, 0, 1, 0)
	p.Visible = (tabName == S.activeTab)
	p.Parent = UI.pageArea
	UI.pages[tabName] = p
end
local function makeDistinctSubTabs(parent, items, getActive, onSelect)
	local count = #items
	local gap = 6
	local totalW = 488
	local w = math.floor((totalW - gap * (count - 1)) / count)
	local btns = {}
	local function refresh(instant)
		local cur = getActive()
		for _, info in ipairs(btns) do
			local active = (info.key == cur)
			local targetBg = active and info.st.color or info.st.dark
			local stripeSize = active and UDim2.new(1, 0, 0, 3) or UDim2.new(0, 0, 0, 3)
			if instant then
				info.btn.BackgroundColor3 = targetBg
				info.stripe.Size = stripeSize
			else
				tween(info.btn, 0.16, { BackgroundColor3 = targetBg })
				tween(info.stripe, 0.18, { Size = stripeSize })
			end
			info.badge.BackgroundColor3 = info.st.color
			info.lbl.TextColor3 = BASE.textWhite
		end
	end
	for i, item in ipairs(items) do
		local st = SUBTAB_STYLES[item.key]
		local btn = Instance.new("TextButton")
		btn.BorderSizePixel = 0
		btn.AutoButtonColor = false
		btn.Position = UDim2.new(0, (i - 1) * (w + gap), 0, 0)
		btn.Size = UDim2.new(0, w, 0, 28)
		btn.Text = ""
		btn.Parent = parent
		local stripe = Instance.new("Frame")
		stripe.BorderSizePixel = 0
		stripe.BackgroundColor3 = BASE.textWhite
		stripe.Position = UDim2.new(0, 0, 1, -3)
		stripe.Size = UDim2.new(0, 0, 0, 3)
		stripe.Parent = btn
		local badge = Instance.new("Frame")
		badge.BorderSizePixel = 0
		badge.BackgroundColor3 = st.color
		badge.Position = UDim2.new(0, 4, 0, 4)
		badge.Size = UDim2.new(0, 20, 0, 20)
		badge.Parent = btn
		addCorner(badge, 0, 4)
		local ico = Instance.new("Frame")
		ico.BackgroundTransparency = 1
		ico.Position = UDim2.new(0, 2, 0, 2)
		ico.Size = UDim2.new(0, 16, 0, 16)
		ico.Parent = badge
		drawIcon(ico, st.icon, BASE.textWhite)
		local lbl = Instance.new("TextLabel")
		lbl.BackgroundTransparency = 1
		lbl.Position = UDim2.new(0, 28, 0, 0)
		lbl.Size = UDim2.new(1, -32, 1, -2)
		lbl.Font = Enum.Font.SourceSansBold
		lbl.TextSize = 14
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.Text = item.label
		lbl.Parent = btn
		addConn(btn.MouseEnter:Connect(function()
			if getActive() ~= item.key then
				tween(btn, 0.12, { BackgroundColor3 = st.color })
			end
		end))
		addConn(btn.MouseLeave:Connect(function()
			refresh(false)
		end))
		addConn(btn.MouseButton1Click:Connect(function()
			onSelect(item.key)
			refresh(false)
		end))
		table.insert(btns, { key = item.key, st = st, btn = btn, stripe = stripe, badge = badge, lbl = lbl })
	end
	table.insert(S.buttonRefreshers, function() refresh(false) end)
	refresh(true)
end
local function getWeldModeRect(subKey, idx, totalW)
	if subKey == "annoy" then
		local bh = 27
		local gapY = 4
		if idx <= 12 then
			local cols = 4
			local bw = math.floor((totalW - (cols - 1) * 6) / cols)
			local c = (idx - 1) % cols
			local r = math.floor((idx - 1) / cols)
			return c * (bw + 6), r * (bh + gapY), bw, bh, 13
		else
			local cols = 3
			local bw = math.floor((totalW - (cols - 1) * 6) / cols)
			local c = idx - 13
			return c * (bw + 6), 3 * (bh + gapY), bw, bh, 14
		end
	elseif subKey == "bang" then
		local bh = 34
		local gapY = 5
		local cols = 3
		local bw = math.floor((totalW - (cols - 1) * 6) / cols)
		if idx <= 6 then
			local c = (idx - 1) % cols
			local r = math.floor((idx - 1) / cols)
			return c * (bw + 6), r * (bh + gapY), bw, bh, 15
		else
			local fullW = cols * bw + (cols - 1) * 6
			return 0, 2 * (bh + gapY), fullW, bh, 15
		end
	elseif subKey == "attach" then
		local cols = 4
		local bh = 27
		local gapY = 4
		local bw = math.floor((totalW - (cols - 1) * 6) / cols)
		local c = (idx - 1) % cols
		local r = math.floor((idx - 1) / cols)
		return c * (bw + 6), r * (bh + gapY), bw, bh, 13
	else
		local cols = 4
		local bh = 34
		local gapY = 5
		local bw = math.floor((totalW - (cols - 1) * 6) / cols)
		local c = (idx - 1) % cols
		local r = math.floor((idx - 1) / cols)
		return c * (bw + 6), r * (bh + gapY), bw, bh, 13
	end
end
-- weld page
do
	local th = TAB_THEMES.weld
	local page = UI.pages.weld
	local modeFrames = {}
	local modesCard = makeCard(page, UDim2.new(0, 0, 0, 32), UDim2.new(1, 0, 0, 148), th.cardA, "weld modes")
	modesCard.ClipsDescendants = true
	makeDistinctSubTabs(page, {
		{ key = "attach", label = "attach" },
		{ key = "bang",   label = "bang" },
		{ key = "orbit",  label = "orbit" },
		{ key = "annoy",  label = "annoy" },
	}, function() return S.weldSub end, function(key)
		S.weldSub = key
		for k, f in pairs(modeFrames) do
			if k == key then
				f.Position = UDim2.new(0, 24, 0, 22)
				f.Visible = true
				tween(f, 0.18, { Position = UDim2.new(0, 8, 0, 22) })
			else
				f.Visible = false
			end
		end
	end)
	for subKey, list in pairs(WELD_MODES) do
		local subFrame = Instance.new("ScrollingFrame")
		subFrame.BackgroundTransparency = 1
		subFrame.BorderSizePixel = 0
		subFrame.Position = UDim2.new(0, 8, 0, 22)
		subFrame.Size = UDim2.new(1, -16, 1, -26)
		subFrame.ScrollBarThickness = 3
		subFrame.ScrollBarImageColor3 = BASE.textWhite
		subFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
		subFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
		subFrame.Visible = (subKey == S.weldSub)
		subFrame.Parent = modesCard
		modeFrames[subKey] = subFrame
		for idx, modeName in ipairs(list) do
			local bx, by, bw, bh, tSize = getWeldModeRect(subKey, idx, 464)
			local isUni = NO_TARGET_MODES[modeName] == true
			local idleC = isUni and BASE.uniIdle or th.btnIdle
			local hoverC = isUni and BASE.uniHover or th.btnHover
			local btn = makeToggleButton(
				subFrame,
				UDim2.new(0, bx, 0, by),
				UDim2.new(0, bw, 0, bh),
				modeName,
				idleC, hoverC, th.btnOn,
				function() return S.weldActive and S.weldMode == modeName end,
				function() startWeld(modeName) end
			)
			btn.TextSize = tSize
		end
		if subKey == "bang" then
			local bx, by, bw, bh, tSize = getWeldModeRect("bang", 7, 464)
			local animBtn = makeToggleButton(
				subFrame,
				UDim2.new(0, bx, 0, by),
				UDim2.new(0, bw, 0, bh),
				"animate",
				BASE.turqIdle, BASE.turqHover, BASE.turqOn,
				function() return S.bangAnimate end,
				function(v)
					S.bangAnimate = v
					if not v and S.weldActive and BANG_MODES[S.weldMode] then
						stopWeldAnim()
					end
					Fns.refreshAllButtons()
				end
			)
			animBtn.TextSize = tSize
		end
	end
	local paramsCard = makeCard(page, UDim2.new(0, 0, 0, 184), UDim2.new(1, 0, 0, 44), th.cardC, nil)
	makeCompactSlider(paramsCard, UDim2.new(0, 8, 0, 5), UDim2.new(0, 154, 0, 34), "speed", 0.2, 5, 0.1,
		function() return S.weldParams.speed end,
		function(v) S.weldParams.speed = v end,
		th.cardA)
	makeCompactSlider(paramsCard, UDim2.new(0, 167, 0, 5), UDim2.new(0, 154, 0, 34), "dist", 0, 15, 0.25,
		function() return S.weldParams.dist end,
		function(v) S.weldParams.dist = v end,
		th.cardA)
	makeCompactSlider(paramsCard, UDim2.new(0, 326, 0, 5), UDim2.new(0, 154, 0, 34), "height", -5, 8, 0.25,
		function() return S.weldParams.height end,
		function(v) S.weldParams.height = v end,
		th.cardA)
	local modsCard = makeCard(page, UDim2.new(0, 0, 0, 232), UDim2.new(1, 0, 0, 56), th.cardB, "modifiers")
	local modKeys = { "spin", "flip", "collide", "shake", "stare", "reverse" }
	for i, mk in ipairs(modKeys) do
		makeToggleButton(
			modsCard,
			UDim2.new(0, 8 + (i - 1) * 79, 0, 21),
			UDim2.new(0, 74, 0, 29),
			mk,
			th.btnIdle, th.btnHover, th.btnOn,
			function() return S.weldMods[mk] end,
			function(v)
				S.weldMods[mk] = v
				if mk == "collide" and S.weldActive and not S.toggles.noclip then
					setSelfCollision(v)
				end
			end
		)
	end
end
-- target page
do
	local th = TAB_THEMES.target
	local page = UI.pages.target
	local infoCard = makeCard(page, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 44), th.cardA, nil)
	UI.infoName = Instance.new("TextLabel")
	UI.infoName.BackgroundTransparency = 1
	UI.infoName.Position = UDim2.new(0, 8, 0, 3)
	UI.infoName.Size = UDim2.new(1, -16, 0, 19)
	UI.infoName.Font = Enum.Font.SourceSansBold
	UI.infoName.TextSize = 16
	UI.infoName.TextXAlignment = Enum.TextXAlignment.Left
	UI.infoName.TextColor3 = BASE.textWhite
	UI.infoName.Text = "target: none"
	UI.infoName.Parent = infoCard
	UI.infoStats = Instance.new("TextLabel")
	UI.infoStats.BackgroundTransparency = 1
	UI.infoStats.Position = UDim2.new(0, 8, 0, 22)
	UI.infoStats.Size = UDim2.new(1, -16, 0, 18)
	UI.infoStats.Font = Enum.Font.SourceSansSemibold
	UI.infoStats.TextSize = 14
	UI.infoStats.TextXAlignment = Enum.TextXAlignment.Left
	UI.infoStats.TextColor3 = Color3.fromRGB(255, 240, 225)
	UI.infoStats.Text = "hp: -- | dist: -- | speed: --"
	UI.infoStats.Parent = infoCard
	local actCard = makeCard(page, UDim2.new(0, 0, 0, 50), UDim2.new(1, 0, 0, 114), th.cardB, "fling & teleport")
	local actions = {
		{ "fling 1s",   function() applyFling(S.target, "up") end },
		{ "sky fling",  function() applyFling(S.target, "sky") end },
		{ "void fling", function() applyFling(S.target, "void") end },
		{ "push fling", function() applyFling(S.target, "push") end },
		{ "tp to",      function() teleportToTarget(CFrame.new(0, 0, 3)) end },
		{ "tp front",   function() teleportToTarget(CFrame.new(0, 0, -4) * CFrame.Angles(0, math.pi, 0)) end },
		{ "tp behind",  function() teleportToTarget(CFrame.new(0, 0, 4)) end },
		{ "tp above",   function() teleportToTarget(CFrame.new(0, 7, 0)) end },
	}
	for i, act in ipairs(actions) do
		local c = (i - 1) % 4
		local r = math.floor((i - 1) / 4)
		makeButton(
			actCard,
			UDim2.new(0, 8 + c * 119, 0, 23 + r * 43),
			UDim2.new(0, 114, 0, 36),
			act[1],
			th.btnIdle, th.btnHover,
			function()
				if not S.target then Fns.notify("select a target first", 2) return end
				act[2]()
			end
		)
	end
	local togCard = makeCard(page, UDim2.new(0, 0, 0, 170), UDim2.new(1, 0, 0, 118), th.cardC, "loops & tracking")
	local targetTogs = {
		{ "loop fling", "loopFling" },
		{ "vel fling",  "velFling" },
		{ "click fling","clickFling" },
		{ "view",       "view" },
		{ "look at",    "lookAt" },
		{ "follow",     "follow" },
		{ "copy anims", "copyAnims" },
		{ "esp box",    "espBox" },
	}
	for i, tg in ipairs(targetTogs) do
		local c = (i - 1) % 4
		local r = math.floor((i - 1) / 4)
		makeToggleButton(
			togCard,
			UDim2.new(0, 8 + c * 119, 0, 23 + r * 44),
			UDim2.new(0, 114, 0, 38),
			tg[1],
			th.btnIdle, th.btnHover, th.btnOn,
			function() return S.toggles[tg[2]] end,
			function(v)
				S.toggles[tg[2]] = v
				if tg[2] == "view" then
					local cam = Workspace.CurrentCamera
					if cam then
						local thum = v and S.target and getHum(getChar(S.target)) or getHum(getChar())
						if thum then cam.CameraSubject = thum end
					end
				elseif tg[2] == "copyAnims" and not v then
					if not (S.weldActive and S.weldMode == "mirror") then
						stopCopiedAnims()
					end
				elseif tg[2] == "espBox" and not v then
					if S.espHighlight then S.espHighlight:Destroy() S.espHighlight = nil end
				elseif (tg[2] == "loopFling" or tg[2] == "velFling") then
					if v then
						saveOrigin()
					elseif not S.weldActive then
						returnToOrigin(true)
					end
				end
				Fns.refreshActivePill()
			end
		)
	end
end
-- self page
do
	local th = TAB_THEMES.self
	local page = UI.pages.self
	local subPages = {}
	makeDistinctSubTabs(page, {
		{ key = "states", label = "states & util" },
		{ key = "move",   label = "movement" },
	}, function() return S.selfSub end, function(key)
		S.selfSub = key
		for k, f in pairs(subPages) do
			if k == key then
				f.Position = UDim2.new(0, (key == "move") and 24 or -24, 0, 34)
				f.Visible = true
				tween(f, 0.18, { Position = UDim2.new(0, 0, 0, 34) })
			else
				f.Visible = false
			end
		end
	end)
	local statesWrap = Instance.new("Frame")
	statesWrap.BackgroundTransparency = 1
	statesWrap.Position = UDim2.new(0, 0, 0, 34)
	statesWrap.Size = UDim2.new(1, 0, 0, 254)
	statesWrap.Visible = (S.selfSub == "states")
	statesWrap.Parent = page
	subPages.states = statesWrap
	local statesCard = makeCard(statesWrap, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 168), th.cardA, "character states")
	local stateDefs = {
		{ "noclip",     "noclip" },
		{ "inf jump",   "infJump" },
		{ "freeze",     "freeze" },
		{ "fly",        "fly" },
		{ "spinbot",    "spinbot" },
		{ "anti fling", "antiFling" },
		{ "no anims",   "noAnims" },
		{ "anti sit",   "antiSit" },
		{ "anti void",  "antiVoid" },
	}
	for i, sd in ipairs(stateDefs) do
		local c = (i - 1) % 3
		local r = math.floor((i - 1) / 3)
		makeToggleButton(
			statesCard,
			UDim2.new(0, 8 + c * 159, 0, 23 + r * 34),
			UDim2.new(0, 154, 0, 29),
			sd[1],
			th.btnIdle, th.btnHover, th.btnOn,
			function() return S.toggles[sd[2]] end,
			function(v)
				S.toggles[sd[2]] = v
				if sd[2] == "noclip" and not v and not S.weldActive then
					setSelfCollision(true)
				elseif sd[2] == "freeze" then
					if v then restoreAntiBang() restoreCsync() end
					local rPart = getRoot(getChar())
					if rPart then rPart.Anchored = v end
				elseif sd[2] == "noAnims" then
					local anim = getChar() and getChar():FindFirstChild("Animate")
					if anim and anim:IsA("LocalScript") then anim.Disabled = v end
				end
			end
		)
	end
	makeButton(statesCard, UDim2.new(0, 8, 0, 128), UDim2.new(0, 233, 0, 32), "trip (ragdoll impulse)", th.btnIdle, th.btnHover, function()
		local hum = getHum(getChar())
		if hum then hum:ChangeState(Enum.HumanoidStateType.FallingDown) end
	end)
	local rigBtn = makeButton(statesCard, UDim2.new(0, 247, 0, 128), UDim2.new(0, 233, 0, 32), "switch rig", BASE.turqIdle, BASE.turqHover, requestRigSwitch)
	function Fns.refreshRigButton()
		if not rigBtn or not rigBtn.Parent then return end
		local hum = getHum(getChar())
		if not hum then
			rigBtn.Text = "switch rig (wait)"
			return
		end
		if hum.RigType == Enum.HumanoidRigType.R15 then
			rigBtn.Text = "switch to r6 (now r15)"
		else
			rigBtn.Text = "switch to r15 (now r6)"
		end
	end
	table.insert(S.buttonRefreshers, Fns.refreshRigButton)
	Fns.refreshRigButton()
	local utilCard = makeCard(statesWrap, UDim2.new(0, 0, 0, 174), UDim2.new(1, 0, 0, 80), th.cardB, "position & reset")
	local utilBtns = {
		{ "save pos",  function() restoreAntiBang() restoreCsync() local r = getRoot(getChar()) if r then S.savedPos = r.CFrame Fns.notify("pos saved", 1.5) end end },
		{ "load pos",  function() restoreAntiBang() restoreCsync() local r = getRoot(getChar()) if r and S.savedPos then r.CFrame = S.savedPos zeroVelocity(getChar()) end end },
		{ "zero vel",  function() zeroVelocity(getChar()) Fns.notify("velocity zeroed", 1.2) end },
		{ "reset all", function() resetAllSelf() Fns.notify("self reset", 1.5) end },
	}
	for i, ub in ipairs(utilBtns) do
		local c = (i - 1) % 2
		local r = math.floor((i - 1) / 2)
		makeButton(utilCard, UDim2.new(0, 8 + c * 239, 0, 23 + r * 28), UDim2.new(0, 233, 0, 24), ub[1], Color3.fromRGB(16, 124, 102), Color3.fromRGB(36, 192, 160), ub[2])
	end
	local moveWrap = Instance.new("Frame")
	moveWrap.BackgroundTransparency = 1
	moveWrap.Position = UDim2.new(0, 0, 0, 34)
	moveWrap.Size = UDim2.new(1, 0, 0, 254)
	moveWrap.Visible = (S.selfSub == "move")
	moveWrap.Parent = page
	subPages.move = moveWrap
	local moveCard = makeCard(moveWrap, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 254), th.cardC, "movement & anim overrides (toggle checkbox)")
	local mList = {
		{ "walkspeed",  0, 200, S.moveParams.walkspeed, "WalkSpeed" },
		{ "jumppower",  0, 300, S.moveParams.jumppower, "JumpPower" },
		{ "hipheight", -5, 20,  S.moveParams.hipheight, "HipHeight" },
		{ "fly speed", 10, 250, S.moveParams.flyspeed,  nil },
		{ "anim speed", 0, 50,  S.moveParams.animspeed, "AnimSpeed" },
	}
	for i, ml in ipairs(mList) do
		makeToggleSlider(
			moveCard,
			UDim2.new(0, 8, 0, 24 + (i - 1) * 44),
			UDim2.new(1, -16, 0, 36),
			ml[1], ml[2], ml[3], ml[4], th.cardA,
			function(on)
				local hum = getHum(getChar())
				if hum and ml[5] == "AnimSpeed" and not on then
					local anim = hum:FindFirstChildOfClass("Animator")
					if anim then
						for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
							pcall(function() tr:AdjustSpeed(1) end)
						end
					end
				elseif hum and ml[5] and ml[5] ~= "AnimSpeed" and not on and S.origDefaults then
					hum[ml[5]] = S.origDefaults[ml[5]]
				end
				applyMovementStats()
			end,
			applyMovementStats
		)
	end
end
-- useful page
do
	local th = TAB_THEMES.useful
	local page = UI.pages.useful
	local espCard = makeCard(page, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 0, 92), th.cardA, "action esp (imgui square)")
	makeToggleButton(
		espCard,
		UDim2.new(0, 8, 0, 24),
		UDim2.new(1, -16, 0, 34),
		"action esp",
		Color3.fromRGB(168, 134, 10), Color3.fromRGB(238, 198, 36), BASE.active,
		function() return S.toggles.actionEsp end,
		function(v)
			S.toggles.actionEsp = v
			if not v then clearEspEntries() end
		end
	)
	local espHint = Instance.new("TextLabel")
	espHint.BackgroundTransparency = 1
	espHint.Position = UDim2.new(0, 8, 0, 62)
	espHint.Size = UDim2.new(1, -16, 0, 24)
	espHint.Font = Enum.Font.SourceSansSemibold
	espHint.TextSize = 13
	espHint.TextXAlignment = Enum.TextXAlignment.Left
	espHint.TextColor3 = BASE.textWhite
	espHint.Text = "imgui square above player -> click arrow for what to do? | Z turns off"
	espHint.Parent = espCard
	local srvCard = makeCard(page, UDim2.new(0, 0, 0, 98), UDim2.new(1, 0, 0, 190), th.cardB, "protection & session")
	makeToggleButton(
		srvCard,
		UDim2.new(0, 8, 0, 23),
		UDim2.new(0, 233, 0, 35),
		"anti bang (walkfling lift)",
		th.btnIdle, th.btnHover, th.btnOn,
		function() return S.toggles.antiBang end,
		function(v)
			S.toggles.antiBang = v
			if v and S.toggles.antiBangCsync then
				S.toggles.antiBangCsync = false
				restoreCsync()
				builtinAntiVoidReturn()
				setBuiltinAntiVoid(false)
				S.csyncOriginCF = nil
				Fns.refreshAllButtons()
			elseif not v then
				restoreAntiBang()
			end
		end
	)
	makeToggleButton(
		srvCard,
		UDim2.new(0, 247, 0, 23),
		UDim2.new(0, 233, 0, 35),
		"anti bang 2 (csync kill)",
		th.btnIdle, th.btnHover, th.btnOn,
		function() return S.toggles.antiBangCsync end,
		function(v)
			S.toggles.antiBangCsync = v
			if v then
				if S.toggles.antiBang then
					S.toggles.antiBang = false
					restoreAntiBang()
				end
				local r = getRoot(getChar())
				S.csyncOriginCF = r and r.CFrame or nil
				S.csyncRealCF = S.csyncOriginCF
				S.csyncPhaseEnd = os.clock() + S.csyncDuration
				S.csyncCooldownUntil = 0
				setBuiltinAntiVoid(true)
				Fns.refreshAllButtons()
			else
				restoreCsync()
				builtinAntiVoidReturn()
				setBuiltinAntiVoid(false)
				S.csyncOriginCF = nil
				S.csyncRealCF = nil
			end
		end
	)
	makeToggleButton(
		srvCard,
		UDim2.new(0, 8, 0, 63),
		UDim2.new(1, -16, 0, 35),
		"anti fling (no player collision)",
		th.btnIdle, th.btnHover, th.btnOn,
		function() return S.toggles.usefulAntiFling end,
		function(v)
			S.toggles.usefulAntiFling = v
			if v then
				setOtherPlayersCollision(false)
			else
				setOtherPlayersCollision(true)
			end
		end
	)
	makeButton(srvCard, UDim2.new(0, 8, 0, 103), UDim2.new(0, 233, 0, 37), "server hop", th.btnIdle, th.btnHover, function()
		Fns.notify("searching servers...", 2)
		task.spawn(function()
			local ok, res = pcall(function()
				return game:HttpGet(string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId))
			end)
			if not ok then Fns.notify("http failed", 2) return end
			local dec = HttpService:JSONDecode(res)
			for _, srv in ipairs(dec.data or {}) do
				if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
					TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, localPlayer)
					return
				end
			end
			Fns.notify("no open servers found", 2)
		end)
	end)
	makeButton(srvCard, UDim2.new(0, 247, 0, 103), UDim2.new(0, 233, 0, 37), "rejoin", th.btnIdle, th.btnHover, function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
	end)
	makeToggleButton(
		srvCard,
		UDim2.new(0, 8, 0, 145), UDim2.new(0, 233, 0, 37),
		"anti afk",
		th.btnIdle, th.btnHover, th.btnOn,
		function() return S.toggles.antiAfk end,
		function(v) S.toggles.antiAfk = v end
	)
	makeToggleButton(
		srvCard,
		UDim2.new(0, 247, 0, 145), UDim2.new(0, 233, 0, 37),
		"respawn pos",
		th.btnIdle, th.btnHover, th.btnOn,
		function() return S.toggles.respawnPos end,
		function(v) S.toggles.respawnPos = v end
	)
end
-- slide-out drawer
UI.drawerShade = Instance.new("TextButton")
UI.drawerShade.BorderSizePixel = 0
UI.drawerShade.AutoButtonColor = false
UI.drawerShade.BackgroundColor3 = Color3.new(0, 0, 0)
UI.drawerShade.BackgroundTransparency = 1
UI.drawerShade.Position = UDim2.new(0, 0, 0, 34)
UI.drawerShade.Size = UDim2.new(1, 0, 1, -34)
UI.drawerShade.Text = ""
UI.drawerShade.Visible = false
UI.drawerShade.ZIndex = 28
UI.drawerShade.Parent = UI.main
UI.drawer = Instance.new("Frame")
UI.drawer.BorderSizePixel = 0
UI.drawer.BackgroundColor3 = BASE.drawer
UI.drawer.Position = UDim2.new(0, -172, 0, 34)
UI.drawer.Size = UDim2.new(0, 170, 0, 374)
UI.drawer.ZIndex = 30
UI.drawer.Parent = UI.main
local greetBox = Instance.new("Frame")
greetBox.BorderSizePixel = 0
greetBox.BackgroundColor3 = Color3.fromRGB(168, 176, 184)
greetBox.Size = UDim2.new(1, 0, 0, 56)
greetBox.ZIndex = 31
greetBox.Parent = UI.drawer
local greetLbl = Instance.new("TextLabel")
greetLbl.BackgroundTransparency = 1
greetLbl.Position = UDim2.new(0, 8, 0, 4)
greetLbl.Size = UDim2.new(1, -16, 1, -8)
greetLbl.Font = Enum.Font.SourceSansBold
greetLbl.TextSize = 15
greetLbl.TextColor3 = BASE.textWhite
greetLbl.Text = "welcome,\n" .. localPlayer.Name
greetLbl.ZIndex = 32
greetLbl.Parent = greetBox
UI.drawerBtns = {}
for i, tabKey in ipairs(TAB_ORDER) do
	local th = TAB_THEMES[tabKey]
	local row = Instance.new("TextButton")
	row.BorderSizePixel = 0
	row.AutoButtonColor = false
	row.BackgroundColor3 = BASE.drawerBtn
	row.Position = UDim2.new(0, 0, 0, 60 + (i - 1) * 44)
	row.Size = UDim2.new(1, 0, 0, 40)
	row.Text = ""
	row.ZIndex = 31
	row.Parent = UI.drawer
	local accent = Instance.new("Frame")
	accent.BorderSizePixel = 0
	accent.BackgroundColor3 = th.badge
	accent.Size = UDim2.new(0, (S.activeTab == tabKey) and 5 or 0, 1, 0)
	accent.ZIndex = 32
	accent.Parent = row
	local lbl = Instance.new("TextLabel")
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.new(0, 14, 0, 0)
	lbl.Size = UDim2.new(1, -50, 1, 0)
	lbl.Font = Enum.Font.SourceSansBold
	lbl.TextSize = 16
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = BASE.textDark
	lbl.Text = th.title
	lbl.ZIndex = 32
	lbl.Parent = row
	local badge = Instance.new("Frame")
	badge.BorderSizePixel = 0
	badge.BackgroundColor3 = th.badge
	badge.Position = UDim2.new(1, -30, 0.5, -11)
	badge.Size = UDim2.new(0, 22, 0, 22)
	badge.ZIndex = 32
	badge.Parent = row
	addCorner(badge, 0, 5)
	local ico = Instance.new("Frame")
	ico.BackgroundTransparency = 1
	ico.Position = UDim2.new(0, 3, 0, 3)
	ico.Size = UDim2.new(0, 16, 0, 16)
	ico.ZIndex = 33
	ico.Parent = badge
	drawIcon(ico, tabKey, BASE.textWhite)
	addConn(row.MouseEnter:Connect(function()
		tween(row, 0.12, { BackgroundColor3 = BASE.drawerAct })
	end))
	addConn(row.MouseLeave:Connect(function()
		local targetCol = (S.activeTab == tabKey) and BASE.drawerAct or BASE.drawerBtn
		tween(row, 0.14, { BackgroundColor3 = targetCol })
	end))
	addConn(row.MouseButton1Click:Connect(function()
		local curIdx = table.find(TAB_ORDER, S.activeTab) or 1
		local nextIdx = table.find(TAB_ORDER, tabKey) or 1
		Fns.switchTab(tabKey, (nextIdx >= curIdx) and 1 or -1)
		Fns.toggleDrawer(false)
	end))
	UI.drawerBtns[tabKey] = { row = row, accent = accent }
end
local stopAllDrawerBtn = makeButton(UI.drawer, UDim2.new(0, 0, 1, -72), UDim2.new(1, 0, 0, 34), "stop actions (Z)", BASE.navBtn, BASE.navHover, function()
	Fns.turnOffQuickAndTargetActions()
	Fns.toggleDrawer(false)
	Fns.notify("turned off", 1.5)
end)
stopAllDrawerBtn.ZIndex = 32
local delGuiBtn = makeButton(UI.drawer, UDim2.new(0, 0, 1, -34), UDim2.new(1, 0, 0, 34), "delete gui", BASE.drawerDel, BASE.header, function()
	Fns.cleanup()
end)
delGuiBtn.ZIndex = 32
-- bottom what to do menu
UI.whatMenu = Instance.new("Frame")
UI.whatMenu.BorderSizePixel = 0
UI.whatMenu.BackgroundColor3 = BASE.body
UI.whatMenu.Position = UDim2.new(0.5, -246, 1, 10)
UI.whatMenu.Size = UDim2.new(0, 492, 0, 184)
UI.whatMenu.Visible = false
UI.whatMenu.ZIndex = 40
UI.whatMenu.Parent = screenGui
local wHeader = Instance.new("Frame")
wHeader.BorderSizePixel = 0
wHeader.BackgroundColor3 = BASE.header
wHeader.Size = UDim2.new(1, 0, 0, 26)
wHeader.ZIndex = 41
wHeader.Parent = UI.whatMenu
UI.whatTitle = Instance.new("TextLabel")
UI.whatTitle.BackgroundTransparency = 1
UI.whatTitle.Position = UDim2.new(0, 8, 0, 0)
UI.whatTitle.Size = UDim2.new(1, -36, 1, 0)
UI.whatTitle.Font = Enum.Font.SourceSansBold
UI.whatTitle.TextSize = 15
UI.whatTitle.TextXAlignment = Enum.TextXAlignment.Left
UI.whatTitle.TextColor3 = BASE.textWhite
UI.whatTitle.Text = "what to do?"
UI.whatTitle.ZIndex = 42
UI.whatTitle.Parent = wHeader
local function closeWhatMenu()
	S.whatAnimStamp = os.clock()
	local st = S.whatAnimStamp
	tween(UI.whatMenu, 0.16, { Position = UDim2.new(0.5, -246, 1, 10) })
	task.delay(0.17, function()
		if S.alive and S.whatAnimStamp == st and UI.whatMenu then
			UI.whatMenu.Visible = false
		end
	end)
end
local wClose = makeButton(wHeader, UDim2.new(1, -24, 0, 2), UDim2.new(0, 22, 0, 22), "x", BASE.danger, BASE.headerBtn, closeWhatMenu)
wClose.ZIndex = 42
local wTabs = {
	{ key = "fling",  col = TAB_THEMES.target.cardB },
	{ key = "attach", col = SUBTAB_STYLES.attach.color },
	{ key = "bang",   col = SUBTAB_STYLES.bang.color },
	{ key = "orbit",  col = SUBTAB_STYLES.orbit.color },
	{ key = "annoy",  col = SUBTAB_STYLES.annoy.color },
	{ key = "tp",     col = TAB_THEMES.useful.cardB },
}
local wPages = {}
local wTabBtns = {}
local function openWhatTab(k)
	S.whatToDoTab = k
	for key, f in pairs(wPages) do f.Visible = (key == k) end
	for key, b in pairs(wTabBtns) do
		tween(b, 0.14, { BackgroundColor3 = (key == k) and b:GetAttribute("OnC") or BASE.navBtn })
	end
end
local wBody = Instance.new("Frame")
wBody.BackgroundTransparency = 1
wBody.Position = UDim2.new(0, 6, 0, 56)
wBody.Size = UDim2.new(1, -12, 1, -62)
wBody.ZIndex = 41
wBody.Parent = UI.whatMenu
for i, wt in ipairs(wTabs) do
	local tb = makeButton(UI.whatMenu, UDim2.new(0, 6 + (i - 1) * 80, 0, 30), UDim2.new(0, 76, 0, 22), wt.key, BASE.navBtn, wt.col, function()
		openWhatTab(wt.key)
	end)
	tb:SetAttribute("OnC", wt.col)
	tb.ZIndex = 42
	wTabBtns[wt.key] = tb
	local pg = Instance.new("ScrollingFrame")
	pg.BackgroundTransparency = 1
	pg.BorderSizePixel = 0
	pg.ScrollBarThickness = 3
	pg.ScrollBarImageColor3 = BASE.navBtn
	pg.AutomaticCanvasSize = Enum.AutomaticSize.Y
	pg.CanvasSize = UDim2.new(0, 0, 0, 0)
	pg.Size = UDim2.new(1, 0, 1, 0)
	pg.Visible = false
	pg.ZIndex = 42
	pg.Parent = wBody
	wPages[wt.key] = pg
end
local function onQuickActivated(saveTpReturn)
	if saveTpReturn then
		restoreAntiBang()
		restoreCsync()
		local r = getRoot(getChar())
		if r and not S.quickTpReturnCF then S.quickTpReturnCF = r.CFrame end
	end
	S.quickActive = true
	closeWhatMenu()
	Fns.refreshActivePill()
	Fns.notify("press Z to turn off", 3.5)
end
do
	local flingOpts = {
		{ "fling 1s",   function(p) applyFling(p, "up") end },
		{ "sky fling",  function(p) applyFling(p, "sky") end },
		{ "void fling", function(p) applyFling(p, "void") end },
		{ "push fling", function(p) applyFling(p, "push") end },
		{ "loop fling", function(p) Fns.setTarget(p) S.toggles.loopFling = true end },
		{ "vel fling",  function(p) Fns.setTarget(p) S.toggles.velFling = true end },
	}
	for i, fo in ipairs(flingOpts) do
		local c, r = (i - 1) % 3, math.floor((i - 1) / 3)
		local b = makeButton(wPages.fling, UDim2.new(0, c * 161, 0, r * 58), UDim2.new(0, 156, 0, 50), fo[1], TAB_THEMES.target.cardB, TAB_THEMES.target.btnHover, function()
			if S.whatToDoTarget then
				Fns.setTarget(S.whatToDoTarget)
				fo[2](S.whatToDoTarget)
				onQuickActivated(false)
				Fns.refreshAllButtons()
			end
		end)
		b.ZIndex = 43
	end
	for _, wKey in ipairs({ "attach", "bang", "orbit", "annoy" }) do
		local list = WELD_MODES[wKey]
		local stCol = SUBTAB_STYLES[wKey].color
		for i, mName in ipairs(list) do
			local bx, by, bw, bh, tSize = getWeldModeRect(wKey, i, 472)
			local isUni = NO_TARGET_MODES[mName] == true
			local idleC = isUni and BASE.uniIdle or stCol
			local hoverC = isUni and BASE.uniHover or BASE.active
			local b = makeButton(wPages[wKey], UDim2.new(0, bx, 0, by), UDim2.new(0, bw, 0, bh), mName, idleC, hoverC, function()
				if S.whatToDoTarget or NO_TARGET_MODES[mName] then
					if S.whatToDoTarget then Fns.setTarget(S.whatToDoTarget) end
					startWeld(mName)
					onQuickActivated(false)
				end
			end)
			b.TextSize = tSize
			b.ZIndex = 43
		end
		if wKey == "bang" then
			local bx, by, bw, bh, tSize = getWeldModeRect("bang", 7, 472)
			local animBtn = makeToggleButton(
				wPages.bang,
				UDim2.new(0, bx, 0, by),
				UDim2.new(0, bw, 0, bh),
				"animate",
				BASE.turqIdle, BASE.turqHover, BASE.turqOn,
				function() return S.bangAnimate end,
				function(v)
					S.bangAnimate = v
					if not v and S.weldActive and BANG_MODES[S.weldMode] then
						stopWeldAnim()
					end
					Fns.refreshAllButtons()
				end
			)
			animBtn.TextSize = tSize
			animBtn.ZIndex = 43
		end
	end
	local tpOpts = {
		{ "tp to",     function() teleportToTarget(CFrame.new(0, 0, 3)) end, true },
		{ "tp behind", function() teleportToTarget(CFrame.new(0, 0, 4)) end, true },
		{ "tp above",  function() teleportToTarget(CFrame.new(0, 7, 0)) end, true },
		{ "follow",    function() S.toggles.follow = true end, true },
		{ "view",      function() S.toggles.view = true local cam = Workspace.CurrentCamera local h = getHum(getChar(S.whatToDoTarget)) if cam and h then cam.CameraSubject = h end end, false },
		{ "look at",   function() S.toggles.lookAt = true end, false },
	}
	for i, to in ipairs(tpOpts) do
		local c, r = (i - 1) % 3, math.floor((i - 1) / 3)
		local b = makeButton(wPages.tp, UDim2.new(0, c * 161, 0, r * 58), UDim2.new(0, 156, 0, 50), to[1], TAB_THEMES.useful.cardB, TAB_THEMES.useful.btnHover, function()
			if S.whatToDoTarget then
				Fns.setTarget(S.whatToDoTarget)
				onQuickActivated(to[3])
				to[2]()
				Fns.refreshAllButtons()
			end
		end)
		b.ZIndex = 43
	end
end
function Fns.openWhatToDoFor(plr)
	S.whatAnimStamp = os.clock()
	S.whatToDoTarget = plr
	UI.whatTitle.Text = "what to do? -> " .. plr.Name
	UI.whatMenu.Visible = true
	tween(UI.whatMenu, 0.22, { Position = UDim2.new(0.5, -246, 1, -196) })
	openWhatTab(S.whatToDoTab)
end
-- tab and drawer controllers
function Fns.refreshAllButtons()
	for _, fn in ipairs(S.buttonRefreshers) do fn() end
end
function Fns.syncSliders()
	for _, fn in ipairs(S.sliderSyncs) do fn() end
end
function Fns.switchTab(tabKey, dir)
	local idx = table.find(TAB_ORDER, tabKey) or 1
	S.activeTab = tabKey
	local th = TAB_THEMES[tabKey]
	UI.headerTitle.Text = "rakbob // " .. th.title
	UI.navTitle.Text = th.title
	UI.navDesc.Text = th.desc
	UI.prevBtn.Visible = (idx > 1)
	UI.nextBtn.Visible = (idx < #TAB_ORDER)
	for k, p in pairs(UI.pages) do
		if k == tabKey then
			p.Position = UDim2.new(0, (dir or 1) * 26, 0, 0)
			p.Visible = true
			tween(p, 0.2, { Position = UDim2.new(0, 0, 0, 0) })
		else
			p.Visible = false
		end
	end
	for k, d in pairs(UI.drawerBtns) do
		local act = (k == tabKey)
		tween(d.accent, 0.16, { Size = UDim2.new(0, act and 5 or 0, 1, 0) })
		tween(d.row, 0.16, { BackgroundColor3 = act and BASE.drawerAct or BASE.drawerBtn })
	end
end
function Fns.toggleDrawer(force)
	if force ~= nil then
		S.drawerOpen = force
	else
		S.drawerOpen = not S.drawerOpen
	end
	if S.drawerOpen then
		UI.dropFrame.Visible = false
		UI.drawerShade.Visible = true
		tween(UI.drawerShade, 0.2, { BackgroundTransparency = 0.65 })
		tween(UI.drawer, 0.22, { Position = UDim2.new(0, 0, 0, 34) })
	else
		tween(UI.drawer, 0.22, { Position = UDim2.new(0, -172, 0, 34) })
		tween(UI.drawerShade, 0.2, { BackgroundTransparency = 1 })
		task.delay(0.22, function()
			if S.alive and not S.drawerOpen and UI.drawerShade then
				UI.drawerShade.Visible = false
			end
		end)
	end
end
addConn(menuBtn.MouseButton1Click:Connect(function()
	if not S.minimized then
		Fns.toggleDrawer()
	end
end))
addConn(UI.drawerShade.MouseButton1Click:Connect(function()
	Fns.toggleDrawer(false)
end))
addConn(minBtn.MouseButton1Click:Connect(function()
	S.minimized = not S.minimized
	UI.dropFrame.Visible = false
	tween(UI.main, 0.2, { Size = S.minimized and UDim2.new(0, 504, 0, 34) or UDim2.new(0, 504, 0, 408) })
	if S.minimized then Fns.toggleDrawer(false) end
end))
-- input and runtime
addConn(UserInputService.InputBegan:Connect(function(inp, gp)
	if gp then return end
	if inp.KeyCode == Enum.KeyCode.Z then
		if S.quickActive or S.weldActive or S.toggles.loopFling or S.toggles.velFling or S.toggles.follow or S.toggles.view or S.toggles.lookAt then
			Fns.turnOffQuickAndTargetActions()
			Fns.notify("turned off", 1.5)
		end
	elseif inp.UserInputType == Enum.UserInputType.MouseButton1 then
		if UserInputService:IsKeyDown(Enum.KeyCode.E) then
			local targetHit = mouse.Target
			if targetHit then
				local mdl = targetHit:FindFirstAncestorOfClass("Model")
				local plr = mdl and Players:GetPlayerFromCharacter(mdl)
				if plr and plr ~= localPlayer then
					Fns.setTarget(plr)
					Fns.notify("target: " .. plr.Name, 1.5)
				end
			end
			return
		elseif S.toggles.clickFling and S.target then
			applyFling(S.target, "up")
		end
	elseif inp.KeyCode == Enum.KeyCode.Space and S.toggles.infJump and not S.weldActive and not S.toggles.fly then
		local hum = getHum(getChar())
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end))
addConn(localPlayer.Idled:Connect(function()
	if S.toggles.antiAfk then
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end
end))
local function hookCharacter(char)
	if not char then return end
	S.antiBangLifted = false
	S.csyncApplied = false
	S.weldAnchor = nil
	S.weldRelCF = nil
	S.weldLastClock = nil
	S.repRootRoot = nil
	S.repRootDesired = nil
	S.repRootBound = nil
	table.clear(S.origPartCollide)
	stopWeldAnim()
	stopCopiedAnims()
	local hum = char:WaitForChild("Humanoid", 5)
	if hum then
		S.origDefaults = {
			WalkSpeed = hum.WalkSpeed,
			JumpPower = hum.JumpPower,
			HipHeight = hum.HipHeight,
		}
		applyMovementStats()
		Fns.refreshAllButtons()
		if S.rigTargetCheck then
			if hum.RigType == S.rigTargetCheck then
				Fns.notify("rig switched to " .. (S.rigTargetCheck == Enum.HumanoidRigType.R15 and "r15" or "r6"), 1.8)
			else
				Fns.notify("rig switch not supported in this game", 2)
			end
			S.rigTargetCheck = nil
		end
		addConn(hum.Died:Connect(function()
			restoreAntiBang(char)
			restoreCsync(char)
			stopWeldAnim()
			stopCopiedAnims()
			local r = getRoot(char)
			if r and S.toggles.respawnPos and not S.rigReturnCF then
				S.deathCFrame = r.CFrame
			end
		end))
		addConn(hum.Seated:Connect(function(isSeated)
			local allowSit = S.weldActive and SIT_MODES[S.weldMode] and not (BANG_MODES[S.weldMode] and S.bangAnimate)
			if isSeated and S.toggles.antiSit and not allowSit then
				hum.Sit = false
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end))
	end
	local retCF = S.rigReturnCF or (S.toggles.respawnPos and S.deathCFrame or nil)
	S.rigReturnCF = nil
	if retCF then
		local r = char:WaitForChild("HumanoidRootPart", 5)
		if r then
			task.wait(0.1)
			r.CFrame = retCF
			zeroVelocity(char)
		end
	end
end
if localPlayer.Character then task.spawn(hookCharacter, localPlayer.Character) end
addConn(localPlayer.CharacterAdded:Connect(hookCharacter))
addConn(Players.PlayerRemoving:Connect(function(plr)
	if S.target == plr then
		if S.weldActive and not NO_TARGET_MODES[S.weldMode] then
			Fns.stopWeld(true)
		end
		stopWeldAnim()
		stopCopiedAnims()
		Fns.setTarget(nil)
	end
	if S.espEntries[plr] then
		if S.espEntries[plr].square then S.espEntries[plr].square:Destroy() end
		S.espEntries[plr] = nil
	end
end))
RunService:BindToRenderStep("RakbobAntiBangRestore", Enum.RenderPriority.First.Value, function()
	if S.alive then
		restoreAntiBang()
		restoreCsync()
	end
end)
-- pre-camera weld sync for zero head/movement delay
RunService:BindToRenderStep("RakbobWeldSync", Enum.RenderPriority.Camera.Value - 1, function()
	syncWeldFrame(false)
end)
addConn(RunService.Stepped:Connect(function()
	if not S.alive then return end
	restoreAntiBang()
	restoreCsync()
	if S.toggles.usefulAntiFling then
		setOtherPlayersCollision(false)
	end
	if S.toggles.noclip or (S.weldActive and not S.weldMods.collide) then
		setSelfCollision(false)
	end
	syncWeldFrame(false)
end))
local function getAnnoyTargetPool()
	local pool = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= localPlayer and not S.whitelist[p.UserId] then
			local tc = getChar(p)
			local tr = getRoot(tc)
			local th = getHum(tc)
			if tr and th and th.Health > 0 then
				table.insert(pool, { plr = p, root = tr })
			end
		end
	end
	return pool
end
local function updateWeldAnimStep(myHum, animIds, spd)
	local mAnim = myHum:FindFirstChildOfClass("Animator")
	if not mAnim then return end
	local keepSet = {}
	for _, animId in ipairs(animIds) do
		local tr = S.weldAnimTracks[animId]
		if not tr then
			local a = Instance.new("Animation")
			a.AnimationId = animId
			local ok, loaded = pcall(function() return mAnim:LoadAnimation(a) end)
			a:Destroy()
			if ok and loaded then
				pcall(function() loaded.Priority = Enum.AnimationPriority.Action4 end)
				loaded.Looped = true
				loaded:Play(0, 1, spd)
				S.weldAnimTracks[animId] = loaded
				tr = loaded
			end
		else
			pcall(function() tr.Priority = Enum.AnimationPriority.Action4 end)
			tr.Looped = true
			if not tr.IsPlaying then
				tr:Play(0, 1, spd)
			else
				tr:AdjustWeight(1, 0)
				tr:AdjustSpeed(spd)
			end
		end
		if tr then
			keepSet[tr] = true
		end
	end
	for _, mTr in ipairs(mAnim:GetPlayingAnimationTracks()) do
		if not keepSet[mTr] then
			pcall(function() mTr:Stop(0) end)
		end
	end
end
local function copyAnimsStep(tHum, myHum)
	local tAnim = tHum:FindFirstChildOfClass("Animator")
	local mAnim = myHum:FindFirstChildOfClass("Animator")
	if not tAnim or not mAnim then return end
	local activeTracks = {}
	for _, tr in ipairs(tAnim:GetPlayingAnimationTracks()) do
		if tr.Animation and tr.IsPlaying and tr.WeightCurrent > 0.001 then
			local id = tr.Animation.AnimationId
			if not activeTracks[id] or tr.WeightCurrent > activeTracks[id].WeightCurrent then
				activeTracks[id] = tr
			end
		end
	end
	local copiedSet = {}
	for id, srcTr in pairs(activeTracks) do
		local loaded = S.copiedTracks[id]
		if not loaded then
			local a = Instance.new("Animation")
			a.AnimationId = id
			local ok, tr = pcall(function() return mAnim:LoadAnimation(a) end)
			a:Destroy()
			if ok and tr then
				pcall(function() tr.Priority = Enum.AnimationPriority.Action4 end)
				tr.Looped = srcTr.Looped
				tr:Play(0, math.clamp(srcTr.WeightCurrent, 0.01, 1), srcTr.Speed)
				pcall(function() tr.TimePosition = srcTr.TimePosition end)
				S.copiedTracks[id] = tr
				loaded = tr
			end
		else
			pcall(function() loaded.Priority = Enum.AnimationPriority.Action4 end)
			loaded.Looped = srcTr.Looped
			if not loaded.IsPlaying then
				loaded:Play(0, math.clamp(srcTr.WeightCurrent, 0.01, 1), srcTr.Speed)
			else
				loaded:AdjustWeight(math.clamp(srcTr.WeightCurrent, 0.01, 1), 0)
				loaded:AdjustSpeed(srcTr.Speed)
			end
			if srcTr.Length > 0 and math.abs(loaded.TimePosition - srcTr.TimePosition) > 0.12 then
				pcall(function() loaded.TimePosition = srcTr.TimePosition end)
			end
		end
		if loaded then
			copiedSet[loaded] = true
		end
	end
	for id, tr in pairs(S.copiedTracks) do
		if not activeTracks[id] then
			pcall(function()
				tr:Stop(0)
				tr:Destroy()
			end)
			S.copiedTracks[id] = nil
		end
	end
	for _, mTr in ipairs(mAnim:GetPlayingAnimationTracks()) do
		if not copiedSet[mTr] then
			pcall(function() mTr:Stop(0) end)
		end
	end
end
-- physics loop
addConn(RunService.Heartbeat:Connect(function(dt)
	if not S.alive then return end
	local char = getChar()
	local myRoot = getRoot(char)
	local myHum = getHum(char)
	restoreAntiBang(char)
	restoreCsync(char)
	if S.returnLockCF and os.clock() < S.returnLockUntil and myRoot then
		myRoot.CFrame = S.returnLockCF
		zeroVelocity(char)
	elseif S.returnLockCF and os.clock() >= S.returnLockUntil then
		S.returnLockCF = nil
	end
	if S.toggles.noclip and char then
		setSelfCollision(false)
	end
	if S.weldActive and (S.weldMode == "hug" or S.weldMode == "face hug") and myHum then
		S.weldAnimIds = getWeldModeAnimIds(S.weldMode, myHum)
	end
	local bangAnimActive = S.weldActive and BANG_MODES[S.weldMode] and S.bangAnimate
	if S.moveParams.animspeed.enabled and myHum and not (S.weldActive and S.weldAnimIds ~= nil) and not bangAnimActive then
		local anim = myHum:FindFirstChildOfClass("Animator")
		if anim then
			for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
				pcall(function() tr:AdjustSpeed(S.moveParams.animspeed.value) end)
			end
		end
	end
	if S.toggles.antiVoid and myRoot and myRoot.Position.Y < -120 then
		myRoot.CFrame = S.savedPos or CFrame.new(0, 30, 0)
		zeroVelocity(char)
	end
	if S.toggles.antiFling and myRoot then
		if myRoot.AssemblyLinearVelocity.Magnitude > 140 then
			myRoot.AssemblyLinearVelocity = Vector3.zero
		end
		if myRoot.AssemblyAngularVelocity.Magnitude > 50 then
			myRoot.AssemblyAngularVelocity = Vector3.zero
		end
	end
	if S.toggles.spinbot and myRoot and not S.weldActive then
		myRoot.CFrame = myRoot.CFrame * CFrame.Angles(0, dt * 18, 0)
	end
	if S.toggles.fly and myRoot and myHum then
		local cam = Workspace.CurrentCamera
		if cam then
			local moveVec = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveVec += cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveVec -= cam.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveVec -= cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveVec += cam.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveVec += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveVec -= Vector3.new(0, 1, 0) end
			local fs = getParam(S.moveParams.flyspeed)
			myRoot.AssemblyLinearVelocity = (moveVec.Magnitude > 0) and (moveVec.Unit * fs) or Vector3.new(0, 0.5, 0)
		end
	end
	-- annoy global modes
	if S.weldActive and NO_TARGET_MODES[S.weldMode] and myRoot and myHum then
		local pool = getAnnoyTargetPool()
		if S.weldMode == "fling all" then
			saveOrigin()
			setSelfCollision(false)
			myHum.AutoRotate = false
			if #pool > 0 then
				local now = os.clock()
				if now >= S.flingAllNext then
					S.flingAllIdx = (S.flingAllIdx % #pool) + 1
					S.flingAllNext = now + math.clamp(0.24 / math.max(S.weldParams.speed, 0.4), 0.08, 0.45)
				end
				if S.flingAllIdx > #pool then S.flingAllIdx = 1 end
				local entry = pool[S.flingAllIdx]
				if entry and entry.root then
					setRepRoot(myRoot, entry.root)
					myRoot.CFrame = entry.root.CFrame
					local vel = Vector3.new(0, 110000, 0)
					myRoot.AssemblyLinearVelocity = vel
					myRoot.Velocity = vel
					myRoot.AssemblyAngularVelocity = Vector3.zero
					myRoot.RotVelocity = Vector3.zero
				end
			else
				setRepRoot(myRoot, nil)
				if S.originCFrame then myRoot.CFrame = S.originCFrame end
				zeroVelocity(char)
			end
		elseif S.weldMode == "fling aura" then
			local radius = math.max(4, S.weldParams.dist * 4)
			local refPos = (S.auraReturnCF and S.auraReturnCF.Position) or myRoot.Position
			local bestRoot, bestDist = nil, radius
			for _, item in ipairs(pool) do
				local dist = (item.root.Position - refPos).Magnitude
				if dist < bestDist then
					bestDist = dist
					bestRoot = item.root
				end
			end
			if bestRoot then
				if not S.auraReturnCF then S.auraReturnCF = myRoot.CFrame end
				setRepRoot(myRoot, bestRoot)
				setSelfCollision(false)
				myRoot.CFrame = bestRoot.CFrame
				local vel = Vector3.new(0, 110000, 0)
				myRoot.AssemblyLinearVelocity = vel
				myRoot.Velocity = vel
				myRoot.AssemblyAngularVelocity = Vector3.zero
				myRoot.RotVelocity = Vector3.zero
			elseif S.auraReturnCF then
				setRepRoot(myRoot, nil)
				myRoot.CFrame = S.auraReturnCF
				zeroVelocity(char)
				S.auraReturnCF = nil
			end
		elseif S.weldMode == "touch fling" then
			local hitRoot = nil
			for _, item in ipairs(pool) do
				if (item.root.Position - myRoot.Position).Magnitude <= 4.3 then
					hitRoot = item.root
					break
				end
			end
			if hitRoot then
				setRepRoot(myRoot, hitRoot)
				local vel = Vector3.new(0, 100000, 0)
				myRoot.AssemblyLinearVelocity = vel
				myRoot.Velocity = vel
				myRoot.AssemblyAngularVelocity = Vector3.zero
				myRoot.RotVelocity = Vector3.zero
			else
				setRepRoot(myRoot, nil)
				if myRoot.AssemblyLinearVelocity.Magnitude > 500 then
					zeroVelocity(char)
				end
			end
		end
	end
	-- target loops
	if S.target and S.target.Parent == Players then
		local tChar = getChar(S.target)
		local tRoot = getRoot(tChar)
		local tHum = getHum(tChar)
		if UI.infoStats and tRoot and myRoot and tHum then
			local dist = (tRoot.Position - myRoot.Position).Magnitude
			local spd = tRoot.AssemblyLinearVelocity.Magnitude
			UI.infoStats.Text = string.format("hp: %d/%d | dist: %.1f | speed: %.1f", math.floor(tHum.Health), math.floor(tHum.MaxHealth), dist, spd)
		end
		if S.weldActive and not NO_TARGET_MODES[S.weldMode] and tChar and tRoot and myRoot and myHum then
			local isBangAnim = BANG_MODES[S.weldMode] == true and S.bangAnimate
			local isSit = SIT_MODES[S.weldMode] == true and not isBangAnim
			local isMirror = (S.weldMode == "mirror")
			if not S.weldMods.collide then
				setSelfCollision(false)
			end
			if isSit then
				stopWeldAnim()
				if not S.weldWasSit then
					for _, st in ipairs(DISABLED_STATES) do
						myHum:SetStateEnabled(st, false)
					end
					myHum:SetStateEnabled(Enum.HumanoidStateType.Jumping, false)
					myHum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
				end
				myHum.PlatformStand = false
				myHum.AutoRotate = false
				if not myHum.Sit then
					myHum.Sit = true
				end
				if myHum:GetState() ~= Enum.HumanoidStateType.Seated then
					myHum:ChangeState(Enum.HumanoidStateType.Seated)
				end
				S.weldWasSit = true
			else
				if S.weldWasSit then
					myHum.Sit = false
					myHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
					myHum:SetStateEnabled(Enum.HumanoidStateType.Jumping, true)
				end
				myHum.Sit = false
				myHum.PlatformStand = true
				myHum.AutoRotate = false
				for _, st in ipairs(DISABLED_STATES) do
					myHum:SetStateEnabled(st, false)
				end
				local activeAnimIds = isBangAnim and getBangAnimIds(myHum) or S.weldAnimIds
				if isMirror and tHum then
					stopWeldAnim()
					copyAnimsStep(tHum, myHum)
				elseif activeAnimIds then
					if not S.toggles.copyAnims then
						stopCopiedAnims()
					end
					local aSpd = isBangAnim and (S.weldParams.speed * 2) or S.weldParams.speed
					updateWeldAnimStep(myHum, activeAnimIds, aSpd)
				else
					stopWeldAnim()
					if not S.toggles.copyAnims then
						stopCopiedAnims()
						local anim = myHum:FindFirstChildOfClass("Animator")
						if anim then
							for _, tr in ipairs(anim:GetPlayingAnimationTracks()) do
								tr:Stop(0)
							end
						end
					end
				end
				S.weldWasSit = false
			end
			syncWeldFrame(true)
		elseif (S.toggles.loopFling or S.toggles.velFling) and tRoot and myRoot then
			S.weldAnchor = nil
			S.weldRelCF = nil
			setRepRoot(myRoot, tRoot)
			setSelfCollision(false)
			if S.toggles.velFling then
				local ang = os.clock() * math.max(1, S.weldParams.speed) * 14
				local sweep = Vector3.new(math.cos(ang) * 1.2, math.sin(ang * 1.6) * 0.7, math.sin(ang) * 1.2)
				local vel = Vector3.new(-math.sin(ang), 0.75, math.cos(ang)).Unit * 120000
				myRoot.CFrame = CFrame.new(tRoot.Position + sweep)
				myRoot.AssemblyLinearVelocity = vel
				myRoot.Velocity = vel
			else
				local vel = Vector3.new(0, 95000, 0)
				myRoot.CFrame = tRoot.CFrame
				myRoot.AssemblyLinearVelocity = vel
				myRoot.Velocity = vel
			end
			myRoot.AssemblyAngularVelocity = Vector3.zero
			myRoot.RotVelocity = Vector3.zero
		elseif S.toggles.follow and tRoot and myRoot then
			myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, 4)
		elseif S.toggles.lookAt and tRoot and myRoot and not S.weldActive then
			myRoot.CFrame = CFrame.new(myRoot.Position, Vector3.new(tRoot.Position.X, myRoot.Position.Y, tRoot.Position.Z))
		end
		if S.toggles.copyAnims and tHum and myHum and not (S.weldActive and (S.weldMode == "mirror" or S.weldAnimIds ~= nil or bangAnimActive)) then
			copyAnimsStep(tHum, myHum)
		elseif not S.toggles.copyAnims and not (S.weldActive and S.weldMode == "mirror") and next(S.copiedTracks) ~= nil then
			stopCopiedAnims()
		end
		if S.toggles.espBox and tChar then
			if not S.espHighlight or S.espHighlight.Parent ~= tChar then
				if S.espHighlight then S.espHighlight:Destroy() end
				local hl = Instance.new("Highlight")
				hl.FillColor = BASE.header
				hl.OutlineColor = BASE.textWhite
				hl.FillTransparency = 0.6
				hl.Parent = tChar
				S.espHighlight = hl
			end
		end
	elseif next(S.copiedTracks) ~= nil then
		stopCopiedAnims()
	end
	-- anti bang
	if S.toggles.antiBang and myRoot and myHum and myHum.Health > 0
		and not S.weldActive and not S.toggles.freeze
		and not S.toggles.loopFling and not S.toggles.velFling then
		S.antiBangVel = myRoot.AssemblyLinearVelocity
		myRoot.CFrame = myRoot.CFrame + Vector3.new(0, S.antiBangOffset, 0)
		myRoot.AssemblyLinearVelocity = S.antiBangVel + Vector3.new(0, 10, 0)
		S.antiBangLifted = true
	elseif S.toggles.antiBangCsync and myRoot and myHum and myHum.Health > 0
		and not S.weldActive and not S.toggles.freeze
		and not S.toggles.loopFling and not S.toggles.velFling then
		setBuiltinAntiVoid(true)
		builtinAntiVoidReturn(char)
		local now = os.clock()
		if now < S.csyncPhaseEnd then
			S.csyncRealCF = myRoot.CFrame
			S.csyncRealVel = myRoot.AssemblyLinearVelocity
			if not S.csyncOriginCF then
				S.csyncOriginCF = S.csyncRealCF
			end
			local rotOnly = S.csyncRealCF - S.csyncRealCF.Position
			myRoot.CFrame = CFrame.new(S.csyncRealCF.Position.X, S.csyncHeight, S.csyncRealCF.Position.Z) * rotOnly
			myRoot.AssemblyLinearVelocity = Vector3.zero
			myRoot.AssemblyAngularVelocity = Vector3.zero
			S.csyncApplied = true
		elseif S.csyncCooldownUntil == 0 then
			zeroVelocity(char)
			S.csyncCooldownUntil = now + S.csyncDuration
		elseif now >= S.csyncCooldownUntil then
			S.csyncOriginCF = myRoot.CFrame
			S.csyncRealCF = S.csyncOriginCF
			S.csyncPhaseEnd = now + S.csyncDuration
			S.csyncCooldownUntil = 0
		end
	end
end))
addConn(RunService.RenderStepped:Connect(function()
	if not S.alive or not S.toggles.actionEsp then return end
	local cam = Workspace.CurrentCamera
	local myRoot = getRoot(getChar())
	if not cam then return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= localPlayer then
			local entry = getOrCreateEspEntry(plr)
			local char = getChar(plr)
			local head = char and char:FindFirstChild("Head")
			local root = getRoot(char)
			local hum = getHum(char)
			local anchor = head or root
			if anchor and hum and hum.Health > 0 then
				local vp, onScr = cam:WorldToViewportPoint(anchor.Position + Vector3.new(0, 2.3, 0))
				if onScr and vp.Z > 0 then
					local dist = myRoot and math.floor((anchor.Position - myRoot.Position).Magnitude) or 0
					entry.infoLbl.Text = string.format("hp %d | %dm", math.floor(hum.Health), dist)
					entry.square.Position = UDim2.new(0, vp.X - 35, 0, vp.Y - 70)
					entry.square.Visible = true
				else
					entry.square.Visible = false
				end
			else
				entry.square.Visible = false
			end
		end
	end
end))
-- full cleanup
function Fns.cleanup()
	if not S.alive then return end
	S.alive = false
	S.rigSwitchPending = false
	S.rigReturnCF = nil
	S.rigTargetCheck = nil
	pcall(function() RunService:UnbindFromRenderStep("RakbobAntiBangRestore") end)
	pcall(function() RunService:UnbindFromRenderStep("RakbobWeldSync") end)
	setRepRoot(getRoot(getChar()) or S.lastRoot, nil)
	restoreAntiBang()
	restoreCsync()
	setOtherPlayersCollision(true)
	builtinAntiVoidReturn()
	setBuiltinAntiVoid(false)
	Fns.turnOffQuickAndTargetActions()
	resetAllSelf()
	clearEspEntries()
	for _, conn in ipairs(S.connections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(S.connections)
	if screenGui then screenGui:Destroy() end
end
addConn(closeBtn.MouseButton1Click:Connect(Fns.cleanup))
Fns.switchTab("weld", 1)
Fns.refreshTargetUI()
