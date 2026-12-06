--[[
	BRUTAL PVP — AIMLOCK 100% CABEZA + ESP VERDE
	--------------------------------------------------------------
	B .......... activa / desactiva el aimlock
	Panel "B" ... ESP, TEAM y slider de FOV
	FOV ........ fijo al centro de la pantalla
	Arrastra ... solo la "B" y el panel
	--------------------------------------------------------------
	Uso en gist:
		loadstring(game:HttpGet("https://gist.githubusercontent.com/TU_USUARIO/ID/raw/archivo.lua"))()
	--------------------------------------------------------------
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players    = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS        = game:GetService("UserInputService")
local CoreGui    = game:GetService("CoreGui")
local WS         = workspace

local LP = Players.LocalPlayer
while not LP do task.wait(0.1) LP = Players.LocalPlayer end

local EXCLUDE = Enum.RaycastFilterType.Exclude or Enum.RaycastFilterType.Blacklist

local CFG = {
	aim       = false,
	esp       = true,
	team      = false,
	rotate    = true,
	fov       = 150,
	minimized = true,
}

local espList    = {}
local teamKeys   = {}
local hasTeams   = false
local target     = nil
local dragSlider = false

local function isTouch(i)
	return i.UserInputType == Enum.UserInputType.Touch
		or i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.MouseMovement
end

local function center()
	local v = WS.CurrentCamera.ViewportSize
	return Vector2.new(v.X / 2, v.Y / 2)
end

---------------------------------------------------------------------
-- GUI
---------------------------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "BrutalAim"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 9999
if not pcall(function() gui.Parent = CoreGui end) then
	gui.Parent = LP:WaitForChild("PlayerGui")
end

local circle = Instance.new("Frame")
circle.BackgroundTransparency = 1
circle.BorderSizePixel = 0
circle.Active = false
circle.Parent = gui
local cCorner = Instance.new("UICorner")
cCorner.CornerRadius = UDim.new(0.5, 0)
cCorner.Parent = circle
local cStroke = Instance.new("UIStroke")
cStroke.Color = Color3.fromRGB(0, 255, 120)
cStroke.Thickness = 2
cStroke.Transparency = 0.25
cStroke.Parent = circle

local icon = Instance.new("TextButton")
icon.Size = UDim2.fromOffset(34, 34)
icon.Position = UDim2.new(0.5, -17, 0.055, 0)
icon.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
icon.BorderSizePixel = 0
icon.Text = "B"
icon.TextColor3 = Color3.fromRGB(255, 255, 255)
icon.Font = Enum.Font.GothamBold
icon.TextSize = 18
icon.AutoButtonColor = false
icon.Parent = gui
local iCorner = Instance.new("UICorner")
iCorner.CornerRadius = UDim.new(0, 7)
iCorner.Parent = icon
local iStroke = Instance.new("UIStroke")
iStroke.Color = Color3.fromRGB(0, 255, 120)
iStroke.Thickness = 1
iStroke.Transparency = 0.35
iStroke.Parent = icon

local panel = Instance.new("Frame")
panel.Size = UDim2.fromOffset(212, 214)
panel.Position = UDim2.new(0.5, -106, 0.13, 0)
panel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
panel.BorderSizePixel = 0
panel.Visible = false
panel.Parent = gui
local pCorner = Instance.new("UICorner")
pCorner.CornerRadius = UDim.new(0, 8)
pCorner.Parent = panel
local pStroke = Instance.new("UIStroke")
pStroke.Color = Color3.fromRGB(0, 255, 120)
pStroke.Thickness = 1
pStroke.Transparency = 0.4
pStroke.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 30)
title.Position = UDim2.fromOffset(10, 0)
title.BackgroundTransparency = 1
title.Text = "B  BRUTAL AIM"
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 13
title.Parent = panel

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.fromOffset(26, 26)
minBtn.Position = UDim2.new(1, -32, 0, 4)
minBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
minBtn.BorderSizePixel = 0
minBtn.Text = "—"
minBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.Parent = panel
local mCorner = Instance.new("UICorner")
mCorner.CornerRadius = UDim.new(0, 6)
mCorner.Parent = minBtn

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 16)
status.Position = UDim2.fromOffset(10, 30)
status.BackgroundTransparency = 1
status.Text = "objetivo: —"
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextColor3 = Color3.fromRGB(0, 255, 120)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.Parent = panel

local function makeRow(y, labelText)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -90, 0, 24)
	lbl.Position = UDim2.fromOffset(10, y)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Color3.fromRGB(235, 235, 235)
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 12
	lbl.Parent = panel

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.fromOffset(54, 24)
	btn.Position = UDim2.new(1, -64, 0, y)
	btn.BackgroundColor3 = Color3.fromRGB(28, 28, 28)
	btn.BorderSizePixel = 0
	btn.Text = "OFF"
	btn.TextColor3 = Color3.fromRGB(150, 150, 150)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.Parent = panel
	local bCorner = Instance.new("UICorner")
	bCorner.CornerRadius = UDim.new(0, 6)
	bCorner.Parent = btn
	return btn
end

local function paint(btn, on)
	btn.Text = on and "ON" or "OFF"
	btn.TextColor3 = on and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(150, 150, 150)
	btn.BackgroundColor3 = on and Color3.fromRGB(0, 255, 120) or Color3.fromRGB(28, 28, 28)
end

local aimBtn  = makeRow(52, "Aimbot cabeza")
local espBtn  = makeRow(82, "ESP verde")
local teamBtn = makeRow(112, "Modo equipo")

local fovLbl = Instance.new("TextLabel")
fovLbl.Size = UDim2.new(1, -20, 0, 16)
fovLbl.Position = UDim2.fromOffset(10, 142)
fovLbl.BackgroundTransparency = 1
fovLbl.Text = "FOV: 150"
fovLbl.TextXAlignment = Enum.TextXAlignment.Left
fovLbl.TextColor3 = Color3.fromRGB(235, 235, 235)
fovLbl.Font = Enum.Font.Gotham
fovLbl.TextSize = 12
fovLbl.Parent = panel

local bar = Instance.new("Frame")
bar.Size = UDim2.new(1, -20, 0, 10)
bar.Position = UDim2.fromOffset(10, 164)
bar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
bar.BorderSizePixel = 0
bar.Parent = panel
local barCorner = Instance.new("UICorner")
barCorner.CornerRadius = UDim.new(0.5, 0)
barCorner.Parent = bar

local fill = Instance.new("Frame")
fill.Size = UDim2.new(0.31, 0, 1, 0)
fill.BackgroundColor3 = Color3.fromRGB(0, 255, 120)
fill.BorderSizePixel = 0
fill.Parent = bar
local fCorner = Instance.new("UICorner")
fCorner.CornerRadius = UDim.new(0.5, 0)
fCorner.Parent = fill

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -20, 0, 26)
hint.Position = UDim2.fromOffset(10, 180)
hint.BackgroundTransparency = 1
hint.Text = "B = aim  •  arrastra la B para moverla"
hint.TextXAlignment = Enum.TextXAlignment.Left
hint.TextColor3 = Color3.fromRGB(120, 120, 120)
hint.Font = Enum.Font.Gotham
hint.TextSize = 10
hint.TextWrapped = true
hint.Parent = panel

local function updateCircle()
	local c = center()
	local r = CFG.fov
	circle.Size = UDim2.fromOffset(r * 2, r * 2)
	circle.Position = UDim2.fromOffset(c.X - r, c.Y - r)
	fovLbl.Text = "FOV: " .. math.floor(r)
	fill.Size = UDim2.new(math.clamp((r - 40) / 360, 0, 1), 0, 1, 0)
end

local function setMinimized(v)
	CFG.minimized = v
	panel.Visible = not v
	icon.Visible = v
	if v then panel.Position = UDim2.new(0.5, -106, 0.13, 0) end
end

updateCircle()
setMinimized(true)
paint(espBtn, CFG.esp)
paint(teamBtn, CFG.team)

---------------------------------------------------------------------
-- arrastre con tap fiable
---------------------------------------------------------------------
local function dragFrame(obj, onTap)
	local activeInput = nil
	local startPos, startTouch, moved = nil, nil, false

	obj.InputBegan:Connect(function(i)
		if isTouch(i) and i.UserInputType ~= Enum.UserInputType.MouseMovement then
			activeInput = i
			startPos, startTouch, moved = obj.Position, i.Position, false
		end
	end)

	UIS.InputChanged:Connect(function(i)
		if activeInput and i == activeInput then
			local d = i.Position - startTouch
			if d.Magnitude > 5 then moved = true end
			if moved then
				obj.Position = UDim2.new(
					startPos.X.Scale, startPos.X.Offset + d.X,
					startPos.Y.Scale, startPos.Y.Offset + d.Y
				)
			end
		end
	end)

	UIS.InputEnded:Connect(function(i)
		if activeInput and i == activeInput then
			activeInput = nil
			if not moved and onTap then onTap() end
		end
	end)
end

dragFrame(icon, function() setMinimized(false) end)
dragFrame(panel)

icon.MouseButton1Click:Connect(function()
	if CFG.minimized then setMinimized(false) end
end)

minBtn.MouseButton1Click:Connect(function() setMinimized(true) end)

local function sliderFrom(x)
	local ap = bar.AbsolutePosition
	local p = math.clamp((x - ap.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
	CFG.fov = math.floor(40 + p * 360)
	updateCircle()
end

bar.InputBegan:Connect(function(i)
	if isTouch(i) and i.UserInputType ~= Enum.UserInputType.MouseMovement then
		dragSlider = true
		sliderFrom(i.Position.X)
	end
end)

UIS.InputChanged:Connect(function(i)
	if dragSlider and i.UserInputType == Enum.UserInputType.Touch then
		sliderFrom(i.Position.X)
	end
end)

UIS.InputEnded:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.Touch then
		dragSlider = false
	end
end)

---------------------------------------------------------------------
-- detección de equipo (multi-vía)
---------------------------------------------------------------------
local ATTRS = { "Team", "TeamId", "TeamName", "team", "teamId", "teamName", "Side", "side", "Squad", "squad" }

local function rawKey(plr)
	if plr.Team then return "T:" .. plr.Team.Name end

	for _, a in ipairs(ATTRS) do
		local v = plr:GetAttribute(a)
		if v ~= nil and v ~= "" then return "A:" .. tostring(v) end
	end

	local ls = plr:FindFirstChild("leaderstats")
	if ls then
		for _, o in ipairs(ls:GetChildren()) do
			local n = o.Name:lower()
			if n:find("team") or n:find("equipo") or n:find("side") then
				return "L:" .. tostring(o.Value)
			end
		end
	end

	local char = plr.Character
	if char then
		for _, a in ipairs(ATTRS) do
			local v = char:GetAttribute(a)
			if v ~= nil and v ~= "" then return "C:" .. tostring(v) end
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then
			for _, a in ipairs(ATTRS) do
				local v = hrp:GetAttribute(a)
				if v ~= nil and v ~= "" then return "H:" .. tostring(v) end
			end
		end
		local par = char.Parent
		if par and par ~= WS and par:IsA("Folder") then
			return "F:" .. par.Name
		end
	end

	local tc = plr.TeamColor
	if tc then return "TC:" .. tostring(tc.Number) end
	return nil
end

local function refreshTeams()
	local keys, distinct = {}, {}
	for _, p in ipairs(Players:GetPlayers()) do
		local k = rawKey(p)
		keys[p] = k
		if k then distinct[k] = true end
	end
	local n = 0
	for _ in pairs(distinct) do n = n + 1 end
	teamKeys = keys
	hasTeams = n >= 2
end

local function sameTeam(plr)
	if plr == LP then return true end
	if not hasTeams then return false end
	local a, b = teamKeys[LP], teamKeys[plr]
	if a and b then return a == b end
	return false
end

---------------------------------------------------------------------
-- visibilidad y selección
---------------------------------------------------------------------
local function visible(char, head)
	local cam = WS.CurrentCamera
	if not cam then return false end
	local myChar = LP.Character
	local myHead = myChar and myChar:FindFirstChild("Head")
	local rp = RaycastParams.new()
	rp.FilterType = EXCLUDE
	local ignore = { char, cam }
	if myChar then table.insert(ignore, myChar) end
	rp.FilterDescendantsInstances = ignore

	local dest = head.Position
	local origins = { cam.CFrame.Position }
	if myHead then table.insert(origins, myHead.Position) end

	for _, o in ipairs(origins) do
		local dir = dest - o
		local hit = WS:Raycast(o, dir, rp)
		if not hit or hit.Distance >= dir.Magnitude - 1.5 then
			return true
		end
	end
	return false
end

local function pickTarget()
	local cam = WS.CurrentCamera
	if not cam then return nil end
	local best, bestD = nil, math.huge
	local myChar = LP.Character
	local c = center()

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local char = plr.Character
			local hum  = char and char:FindFirstChildOfClass("Humanoid")
			local head = char and char:FindFirstChild("Head")
			if char and hum and head and hum.Health > 0 and char ~= myChar then
				if not (CFG.team and sameTeam(plr)) then
					local sp, on = cam:WorldToViewportPoint(head.Position)
					if on and sp.Z > 0 then
						local d = (Vector2.new(sp.X, sp.Y) - c).Magnitude
						if d <= CFG.fov and d < bestD and visible(char, head) then
							best, bestD = { char = char, head = head, plr = plr }, d
						end
					end
				end
			end
		end
	end
	return best
end

local function applyAim(headPos)
	local cam = WS.CurrentCamera
	if not cam then return end
	local origin = cam.CFrame.Position
	local dir = headPos - origin
	if dir.Magnitude < 0.1 then return end
	cam.CFrame = CFrame.lookAt(origin, headPos)
end

local function clearESP()
	for plr, hl in pairs(espList) do
		if hl then hl:Destroy() end
		espList[plr] = nil
	end
end

local function newHighlight(char)
	local hl = Instance.new("Highlight")
	hl.Name = "BrutalAimESP"
	hl.Adornee = char
	hl.FillTransparency = 0.6
	hl.OutlineTransparency = 0
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Parent = char
	return hl
end

local function refreshESP()
	if not CFG.esp then clearESP() return end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LP then
			local char = plr.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if char and hum and hum.Health > 0 then
				local hl = espList[plr]
				if not hl or hl.Adornee ~= char then
					if hl then hl:Destroy() end
					hl = newHighlight(char)
					espList[plr] = hl
				end
				local col = (CFG.team and sameTeam(plr))
					and Color3.fromRGB(140, 255, 190)
					or Color3.fromRGB(0, 255, 110)
				hl.FillColor = col
				hl.OutlineColor = col
			elseif espList[plr] then
				espList[plr]:Destroy()
				espList[plr] = nil
			end
		end
	end
	for plr, hl in pairs(espList) do
		if not plr.Parent then hl:Destroy() espList[plr] = nil end
	end
end

local function aimStep()
	if not CFG.aim then
		target = nil
		status.Text = "objetivo: —"
		return
	end

	local char = LP.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not char or not hum or hum.Health <= 0 then return end

	local t = pickTarget()
	target = t

	if not t then
		status.Text = "objetivo: —"
		return
	end

	applyAim(t.head.Position)
	status.Text = "objetivo: " .. t.plr.Name

	if CFG.rotate then
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then
			local flat = Vector3.new(t.head.Position.X, hrp.Position.Y, t.head.Position.Z)
			if (flat - hrp.Position).Magnitude > 0.1 then
				hrp.CFrame = CFrame.lookAt(hrp.Position, flat)
			end
		end
	end
end

RunService:BindToRenderStep("BrutalAimStep", Enum.RenderPriority.Camera.Value + 10, aimStep)

RunService.Heartbeat:Connect(function()
	if CFG.aim and target and target.head and target.head.Parent then
		applyAim(target.head.Position)
	end
end)

task.spawn(function()
	while gui.Parent do
		pcall(refreshTeams)
		task.wait(0.5)
	end
end)

task.spawn(function()
	while gui.Parent do
		pcall(refreshESP)
		task.wait(0.4)
	end
end)

---------------------------------------------------------------------
-- binds
---------------------------------------------------------------------
local function setAim(v)
	CFG.aim = v
	paint(aimBtn, v)
	if not v then target = nil status.Text = "objetivo: —" end
end

aimBtn.MouseButton1Click:Connect(function() setAim(not CFG.aim) end)

espBtn.MouseButton1Click:Connect(function()
	CFG.esp = not CFG.esp
	paint(espBtn, CFG.esp)
	if not CFG.esp then clearESP() end
end)

teamBtn.MouseButton1Click:Connect(function()
	CFG.team = not CFG.team
	paint(teamBtn, CFG.team)
	pcall(refreshTeams)
	clearESP()
end)

if UIS.KeyboardEnabled then
	UIS.InputBegan:Connect(function(i, gp)
		if gp then return end
		if i.KeyCode == Enum.KeyCode.B then
			setAim(not CFG.aim)
		end
	end)
end

WS:GetPropertyChangedSignal("CurrentCamera"):Connect(updateCircle)
WS.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateCircle)
