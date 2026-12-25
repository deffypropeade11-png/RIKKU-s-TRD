-- RIKKUSTRD: Fly, Noclip and Avatar Customizer in one LocalScript.
-- Put it in StarterPlayer > StarterPlayerScripts. Remove the older copies.
-- Runs only in Studio or for the owner of a user-owned game.
-- Avatar changes are local only: others can't see them and they aren't saved.
print("RIKKUS 1: script started")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Catalog = game:GetService("AvatarEditorService")
local player = Players.LocalPlayer

-- Studio testing or the game owner only
local isOwner = game.CreatorType == Enum.CreatorType.User and player.UserId == game.CreatorId
if not (RunService:IsStudio() or isOwner) then return end

local playerGui = player:WaitForChild("PlayerGui")
if playerGui:FindFirstChild("RikkusUI") then return end -- already running

local PINK, LILAC = Color3.fromRGB(255,143,186), Color3.fromRGB(184,160,255)
local CREAM, CARD = Color3.fromRGB(255,247,251), Color3.fromRGB(255,232,243)
local INK, WHITE = Color3.fromRGB(92,62,100), Color3.new(1,1,1)

local function tween(o, props, t, style)
	TweenService:Create(o, TweenInfo.new(t or 0.22, style or Enum.EasingStyle.Quint), props):Play()
end
local function make(class, props, parent)
	local o = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end
local function round(o, r) make("UICorner", {CornerRadius = UDim.new(0, r or 12)}, o) end

local function button(parent, label, onClick, props)
	local b = make("TextButton", {Text = label, Font = Enum.Font.FredokaOne, TextSize = 14, TextWrapped = true,
		TextColor3 = INK, BackgroundColor3 = CARD, BorderSizePixel = 0, Size = UDim2.new(1,0,0,42)}, parent)
	for k, v in props or {} do b[k] = v end
	round(b)
	local s = make("UIScale", {}, b)
	b.MouseEnter:Connect(function() tween(s, {Scale = 1.04}, 0.12) end)
	b.MouseLeave:Connect(function() tween(s, {Scale = 1}, 0.12) end)
	b.Activated:Connect(function()
		s.Scale = 0.93
		tween(s, {Scale = 1}, 0.25, Enum.EasingStyle.Back)
		onClick(b)
	end)
	return b
end

---------------------------------------------------------------- window
local gui = make("ScreenGui", {Name = "RikkusUI", ResetOnSpawn = false}, playerGui)
local window = make("Frame", {AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,10,0.55,0),
	Size = UDim2.fromScale(0.9,0.72), BackgroundColor3 = CREAM, Visible = false}, gui)
round(window, 22)
make("UIStroke", {Color = PINK, Thickness = 2}, window)
make("UISizeConstraint", {MaxSize = Vector2.new(370,480)}, window)
local scale = make("UIScale", {Scale = 0.6}, window)

local header = make("TextLabel", {Text = "✿ Rikkus ✿", Font = Enum.Font.FredokaOne, TextSize = 20,
	TextColor3 = INK, BackgroundColor3 = WHITE, Position = UDim2.fromOffset(8,8), Size = UDim2.new(1,-16,0,38)}, window)
round(header, 16)
make("UIGradient", {Color = ColorSequence.new(PINK, LILAC)}, header)

local open = false
button(gui, "♡ Menu", function()
	open = not open
	if open then window.Visible = true end
	tween(scale, {Scale = open and 1 or 0.6}, 0.25, open and Enum.EasingStyle.Back or nil)
	if not open then
		task.delay(0.25, function() if not open then window.Visible = false end end)
	end
end, {Size = UDim2.fromOffset(96,36), Position = UDim2.new(0.5,-48,0,60), BackgroundColor3 = PINK, ZIndex = 10})

local toastLabel = make("TextLabel", {AnchorPoint = Vector2.new(0.5,0), Position = UDim2.new(0.5,0,0,-90),
	Size = UDim2.fromOffset(300,44), BackgroundColor3 = LILAC, TextColor3 = WHITE,
	Font = Enum.Font.FredokaOne, TextSize = 15, TextWrapped = true}, gui)
round(toastLabel)
local toastId = 0
local function toast(msg)
	toastId += 1
	local id = toastId
	toastLabel.Text = msg
	tween(toastLabel, {Position = UDim2.new(0.5,0,0,10)})
	task.delay(2.5, function()
		if id == toastId then tween(toastLabel, {Position = UDim2.new(0.5,0,0,-90)}) end
	end)
end

---------------------------------------------------------------- movement
local flying, noclip, vertical = false, false, 0
local mover, attach
local solid = {} -- parts whose collision noclip turned off

local function parts()
	local c = player.Character
	local h = c and c:FindFirstChildOfClass("Humanoid")
	local r = c and c:FindFirstChild("HumanoidRootPart")
	return c, h, r
end

local function setFly(on)
	if mover then mover:Destroy() mover = nil end
	if attach then attach:Destroy() attach = nil end
	flying, vertical = false, 0
	local _, _, root = parts()
	if on and root then
		attach = make("Attachment", {}, root)
		mover = make("LinearVelocity", {Attachment0 = attach, MaxForce = 1e6,
			RelativeTo = Enum.ActuatorRelativeTo.World, VectorVelocity = Vector3.new(0,15,0)}, root)
		flying = true
	end
	return flying
end

local function setNoclip(on)
	noclip = on
	if not on then
		for part in solid do part.CanCollide = true end
		table.clear(solid)
	end
	return on
end

RunService.Stepped:Connect(function()
	local c = player.Character
	if not (noclip and c) then return end
	for _, p in c:GetDescendants() do
		if p:IsA("BasePart") and p.CanCollide then
			solid[p] = true
			p.CanCollide = false
		end
	end
end)

RunService.Heartbeat:Connect(function(dt)
	local _, hum = parts()
	if not (mover and hum) then return end
	local up = vertical
	if not UIS:GetFocusedTextBox() then
		if UIS:IsKeyDown(Enum.KeyCode.Space) then up = 1 end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then up = -1 end
	end
	local goal = (hum.MoveDirection + Vector3.new(0, up, 0)) * 50
	mover.VectorVelocity = mover.VectorVelocity:Lerp(goal, math.min(dt * 8, 1))
end)

---------------------------------------------------------------- avatar
local worn = {}    -- [asset id] = {name, kind}
local hidden = {}  -- [original accessory name] = the accessory
local clothes = {} -- Shirt / Pants = {id, name, template}
local busy = false -- one avatar change at a time
local skin, original

local function templateProp(kind) return kind .. "Template" end

local function loadAsset(id, kind)
	local ok, model = pcall(function()
		local d = Instance.new("HumanoidDescription")
		if kind == "Shirt" or kind == "Pants" then
			d[kind] = id
		else
			d:SetAccessories({{AssetId = id, AccessoryType = Enum.AccessoryType[kind], IsLayered = false}}, true)
		end
		local _, hum = parts()
		return Players:CreateHumanoidModelFromDescription(d, hum.RigType)
	end)
	if not ok then warn(model) end
	return ok and model or nil
end

-- client-side accessories don't weld themselves
local function attachAccessory(acc, id)
	local c = player.Character
	local handle = acc:FindFirstChild("Handle")
	if not (c and handle) then return false end
	for _, w in handle:GetChildren() do
		if w:IsA("Weld") then w:Destroy() end
	end
	local mine = handle:FindFirstChildOfClass("Attachment")
	local target, body = nil, c:FindFirstChild("Head")
	for _, a in c:GetDescendants() do
		if mine and a:IsA("Attachment") and a.Name == mine.Name and a.Parent.Parent == c then
			target, body = a, a.Parent
		end
	end
	if not body then return false end
	handle.CanCollide, handle.Massless, handle.Anchored = false, true, false
	acc:SetAttribute("Item", id)
	acc.Parent = c
	make("Weld", {Part0 = body, Part1 = handle, C0 = target and target.CFrame or CFrame.new(),
		C1 = mine and mine.CFrame or CFrame.new()}, handle)
	return true
end

local function paintSkin(model, color)
	for _, p in model:GetChildren() do
		if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then p.Color = color end
	end
end

local function setClothing(kind, template)
	local c = player.Character
	if not c then return end
	local item = c:FindFirstChildOfClass(kind) or make(kind, {}, c)
	item[templateProp(kind)] = template
end

local function wear(id, name, kind)
	if not original then toast("Character is still loading") return end
	if clothes[kind] and clothes[kind].id == id then -- tap again to take off
		clothes[kind] = nil
		setClothing(kind, original[kind])
		toast("Removed " .. name)
		return
	end
	if worn[id] then
		worn[id] = nil
		for _, a in player.Character:GetChildren() do
			if a:GetAttribute("Item") == id then a:Destroy() end
		end
		toast("Removed " .. name)
		return
	end
	local model = loadAsset(id, kind)
	if not model then toast("Couldn't load that item") return end
	local done = false
	if kind == "Shirt" or kind == "Pants" then
		local item = model:FindFirstChildOfClass(kind)
		if item then
			local template = item[templateProp(kind)]
			clothes[kind] = {id = id, name = name, template = template}
			setClothing(kind, template)
			done = true
		end
	else
		local acc = model:FindFirstChildOfClass("Accessory")
		if acc and attachAccessory(acc, id) then
			worn[id] = {name = name, kind = kind}
			done = true
		end
	end
	model:Destroy()
	toast(done and ("Wearing " .. name .. " ✨") or "Couldn't equip that item")
end

-- runs an avatar change so that two of them never overlap
local function guarded(fn, ...)
	if busy then toast("Still working...") return false end
	busy = true
	local ok, err = pcall(fn, ...)
	busy = false
	if not ok then warn(err) toast("Avatar change failed") end
	return ok
end

local function equip(id, name, kind)
	guarded(wear, id, name, kind)
end

local function restoreClothes()
	table.clear(clothes)
	if not original then return end
	for _, kind in {"Shirt", "Pants"} do setClothing(kind, original[kind]) end
end

local function restoreSkin()
	skin = nil
	if not original then return end
	for part, color in original.colors do part.Color = color end
end

local function onCharacter(c)
	original = nil
	setFly(false)
	table.clear(solid)
	c:WaitForChild("Humanoid")
	if not player:HasAppearanceLoaded() then task.wait(2) end
	task.wait(0.5)
	if player.Character ~= c then return end
	local snap = {Shirt = "", Pants = "", colors = {}}
	for _, o in c:GetChildren() do
		if o:IsA("BasePart") then snap.colors[o] = o.Color end
		if o:IsA("Shirt") then snap.Shirt = o.ShirtTemplate end
		if o:IsA("Pants") then snap.Pants = o.PantsTemplate end
	end
	original = snap
	-- reapply the custom look after respawning
	for name in hidden do
		local a = c:FindFirstChild(name)
		if a then hidden[name] = a a.Parent = nil end
	end
	busy = true
	for id, item in worn do
		if player.Character ~= c then break end
		local model = loadAsset(id, item.kind)
		local acc = model and model:FindFirstChildOfClass("Accessory")
		if acc then attachAccessory(acc, id) end
		if model then model:Destroy() end
	end
	for kind, item in clothes do setClothing(kind, item.template) end
	if skin then paintSkin(c, skin) end
	busy = false
end

---------------------------------------------------------------- tabs
local names = {"Move", "Items", "Worn", "Skin"}
local holder = make("Frame", {BackgroundTransparency = 1, ClipsDescendants = true,
	Position = UDim2.fromOffset(8,90), Size = UDim2.new(1,-16,1,-98)}, window)
local tabs, view = {}, 0

local function scroller(parent, pos, size, grid)
	local f = make("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
		Position = pos, Size = size, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, parent)
	if grid then
		make("UIGridLayout", {CellSize = UDim2.new(0.333,-7,0,grid), CellPadding = UDim2.fromOffset(6,6),
			SortOrder = Enum.SortOrder.LayoutOrder}, f)
	else
		make("UIListLayout", {Padding = UDim.new(0,7), SortOrder = Enum.SortOrder.LayoutOrder}, f)
	end
	return f
end

local function preview(parent, color)
	local vp = make("ViewportFrame", {Size = UDim2.new(1,0,0,130), BackgroundColor3 = CARD}, parent)
	round(vp)
	local c = player.Character
	if not c then return end
	c.Archivable = true
	local copy = c:Clone()
	for _, o in copy:GetDescendants() do
		if o:IsA("LuaSourceContainer") then o:Destroy() end
	end
	if color then paintSkin(copy, color) end
	copy.Parent = make("WorldModel", {}, vp)
	local root = copy:FindFirstChild("HumanoidRootPart")
	if root then
		local cam = make("Camera", {CFrame = CFrame.lookAt((root.CFrame * CFrame.new(0,0.5,-8)).Position, root.Position)}, vp)
		cam.FieldOfView = 50
		vp.CurrentCamera = cam
	end
	return vp
end

local pages = {}
local full = UDim2.fromScale(1,1)

function pages.Move(page)
	local list = scroller(page, UDim2.new(), full)
	local function toggle(label, get, set)
		local b = button(list, "", function(b)
			local on = set(not get())
			b.Text = label .. (on and "  •  ON" or "  •  OFF")
			tween(b, {BackgroundColor3 = on and PINK or CARD})
			toast(label .. (on and " is ON ✨" or " is OFF"))
		end)
		b.Text = label .. (get() and "  •  ON" or "  •  OFF")
		b.BackgroundColor3 = get() and PINK or CARD
	end
	toggle("✈ Fly", function() return flying end, setFly)
	toggle("◇ Noclip", function() return noclip end, setNoclip)
	for _, e in {{"▲ Up", 1}, {"● Hover", 0}, {"▼ Down", -1}} do
		button(list, e[1], function() vertical = e[2] end, {Size = UDim2.new(1,0,0,32)})
	end
end

local CATEGORIES = {{"Hats","Hat","Hat"}, {"Hair","HairAccessory","Hair"}, {"Face","FaceAccessory","Face"},
	{"Neck","NeckAccessory","Neck"}, {"Shoulder","ShoulderAccessory","Shoulder"}, {"Front","FrontAccessory","Front"},
	{"Back","BackAccessory","Back"}, {"Waist","WaistAccessory","Waist"}, {"Shirts","Shirt","Shirt"}, {"Pants","Pants","Pants"}}
local cache = {}

function pages.Items(page)
	local chips = scroller(page, UDim2.new(), UDim2.new(1,0,0,74), 32)
	chips.UIGridLayout.CellSize = UDim2.new(0.25,-7,0,32)
	local grid = scroller(page, UDim2.fromOffset(0,80), UDim2.new(1,0,1,-80), 112)
	local request = 0
	local function show(cat)
		request += 1
		local mine = request
		for _, o in grid:GetChildren() do
			if o:IsA("GuiButton") then o:Destroy() end
		end
		toast("Loading " .. cat[1] .. "...")
		local ok, items = true, cache[cat[2]]
		if not items then
			ok, items = pcall(function()
				local q = CatalogSearchParams.new()
				q.AssetTypes = {Enum.AvatarAssetType[cat[2]]}
				return Catalog:SearchCatalog(q):GetCurrentPage()
			end)
		end
		if mine ~= request or not grid.Parent then return end
		if not ok then toast("Catalog unavailable, try again") return end
		cache[cat[2]] = items
		toast("Tap to wear, tap again to remove")
		for _, item in items do
			local b = button(grid, "", function() equip(item.Id, item.Name, cat[3]) end)
			make("ImageLabel", {BackgroundTransparency = 1, Position = UDim2.new(0.5,-36,0,4), Size = UDim2.fromOffset(72,72),
				Image = "rbxthumb://type=Asset&id=" .. item.Id .. "&w=150&h=150"}, b)
			make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.fromOffset(3,77), Size = UDim2.new(1,-6,0,32),
				Text = item.Name, TextColor3 = INK, TextSize = 11, TextWrapped = true, Font = Enum.Font.Gotham}, b)
		end
	end
	for _, cat in CATEGORIES do
		button(chips, cat[1], function() show(cat) end, {TextSize = 12})
	end
	task.spawn(show, CATEGORIES[1])
end

local show

function pages.Worn(page)
	local list = scroller(page, UDim2.new(), full)
	preview(list)
	local c = player.Character
	for _, a in c and c:GetChildren() or {} do
		if a:IsA("Accessory") then
			local id = a:GetAttribute("Item")
			local label = id and worn[id] and worn[id].name or a.Name
			button(list, "✕ " .. label, function()
				guarded(function()
					if id then worn[id] = nil a:Destroy() else hidden[a.Name] = a a.Parent = nil end
				end)
				show("Worn")
			end)
		end
	end
	for kind, item in clothes do
		button(list, kind .. ": " .. item.name, function() toast("Use restore below to undo") end)
	end
	button(list, "Restore original clothing", function()
		if guarded(restoreClothes) then show("Worn") toast("Clothing restored") end
	end)
	button(list, "Reset whole avatar", function()
		if not original then toast("Character is still loading") return end
		if busy then toast("Still working...") return end
		for _, a in player.Character:GetChildren() do
			if a:GetAttribute("Item") then a:Destroy() end
		end
		for _, a in hidden do a.Parent = player.Character end
		table.clear(worn)
		table.clear(hidden)
		restoreClothes()
		restoreSkin()
		show("Worn")
		toast("Original avatar restored ✨")
	end, {BackgroundColor3 = PINK})
end

function pages.Skin(page)
	local list = scroller(page, UDim2.new(), full)
	local picked = skin
	local top = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,0,0,130), LayoutOrder = 1}, list)
	preview(top, picked)
	local swatches = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1,0,0,74), LayoutOrder = 2}, list)
	make("UIGridLayout", {CellSize = UDim2.new(1/6,-6,0,32), CellPadding = UDim2.fromOffset(6,6)}, swatches)
	for _, hex in {"FFE0C4","F5C9A3","EAB38A","D99A6C","C68642","A86B3C","8D5524","6B3F22","4A2C17","FFC8DD","CDB4DB","BDE0FE"} do
		local color = Color3.fromHex(hex)
		button(swatches, "", function()
			picked = color
			top:ClearAllChildren()
			preview(top, color)
		end, {BackgroundColor3 = color})
	end
	button(list, "Apply skin color", function()
		if not (picked and original) then toast("Pick a color first") return end
		skin = picked
		paintSkin(player.Character, skin)
		toast("Skin color applied ✨")
	end, {BackgroundColor3 = PINK, LayoutOrder = 3})
	button(list, "Restore original skin", function() restoreSkin() show("Skin") toast("Skin restored") end, {LayoutOrder = 4})
end

function show(name)
	view += 1
	holder:ClearAllChildren()
	for key, b in tabs do tween(b, {BackgroundColor3 = key == name and PINK or CARD}) end
	local page = make("Frame", {BackgroundTransparency = 1, Size = full, Position = UDim2.fromScale(0.25,0)}, holder)
	tween(page, {Position = UDim2.new()}, 0.3)
	pages[name](page)
end

for i, name in names do
	tabs[name] = button(window, name, function() show(name) end,
		{Size = UDim2.new(0.25,-8,0,32), Position = UDim2.new((i-1)/4,4,0,52)})
end

player.CharacterAdded:Connect(function(c)
	onCharacter(c)
	show("Move")
end)
show("Move")
if player.Character then task.spawn(onCharacter, player.Character) end
print("RIKKUS 2: menu built")
