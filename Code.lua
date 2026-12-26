local M = {}
M.Players = game:GetService("Players")
M.TweenService = game:GetService("TweenService")
M.UserInputService = game:GetService("UserInputService")
M.RunService = game:GetService("RunService")
M.Stats = game:GetService("Stats")
M.MarketplaceService = game:GetService("MarketplaceService")

M.player = M.Players.LocalPlayer
M.parent = (gethui and gethui()) or M.player:WaitForChild("PlayerGui")

M.old = M.parent:FindFirstChild("Minerva")
if M.old then M.old:Destroy() end

M.Themes = {
	Dark = {logo = "rbxthumb://type=Asset&id=103052860192454&w=420&h=420", bg = Color3.fromRGB(0, 0, 0), card = Color3.fromRGB(20, 20, 20), line = Color3.fromRGB(48, 48, 48), text = Color3.fromRGB(255, 255, 255), muted = Color3.fromRGB(140, 140, 140)},
	Light = {logo = "rbxthumb://type=Asset&id=107042765035027&w=420&h=420", bg = Color3.fromRGB(255, 255, 255), card = Color3.fromRGB(242, 242, 242), line = Color3.fromRGB(218, 218, 218), text = Color3.fromRGB(0, 0, 0), muted = Color3.fromRGB(120, 120, 120)},
}

M.Themes.Dark.accent, M.Themes.Light.accent = M.Themes.Dark.text, M.Themes.Light.text
M.themeName = "Dark"
M.theme = M.Themes[M.themeName]
M.registry, M.connections = {}, {}

function M.connect(signal, callback)
	local connection = signal:Connect(callback)
	table.insert(M.connections, connection)
	return connection
end

function M.tween(object, time, props, style, direction)
	local t = M.TweenService:Create(object, TweenInfo.new(time, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out), props)
	t:Play()
	return t
end

function M.create(class, props, children)
	local object = Instance.new(class)
	local parentObject = props.Parent
	props.Parent = nil
	for key, value in pairs(props) do object[key] = value end
	for _, child in ipairs(children or {}) do child.Parent = object end
	object.Parent = parentObject
	return object
end

function M.paint(object, property, key)
	table.insert(M.registry, {object, property, key})
	object[property] = M.theme[key]
	return object
end

function M.corner(radius)
	return M.create("UICorner", {CornerRadius = UDim.new(0, radius)})
end

function M.stroke(target, key, thickness)
	local s = M.create("UIStroke", {Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = target})
	return M.paint(s, "Color", key)
end

function M.label(props, key)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Enum.Font.BuilderSans
	return M.paint(M.create("TextLabel", props), "TextColor3", key)
end

M.gui = M.create("ScreenGui", {Name = "Minerva", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 50, IgnoreGuiInset = true, Parent = M.parent})

M.window = M.create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(860, 540), ClipsDescendants = true, Active = true, Parent = M.gui}, {M.corner(16)})
M.paint(M.window, "BackgroundColor3", "bg")
M.stroke(M.window, "line")
M.scale = M.create("UIScale", {Scale = 0, Parent = M.window})

M.top = M.create("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, Active = true, Parent = M.window})
M.brand = {}
M.brand.zone = M.create("Frame", {Position = UDim2.fromOffset(14, 8), Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, Parent = M.top})
M.brand.logo = M.paint(M.create("ImageLabel", {Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Parent = M.brand.zone}), "Image", "logo")
M.brand.clip = M.create("Frame", {Position = UDim2.fromOffset(33, 0), Size = UDim2.fromOffset(0, 32), BackgroundTransparency = 1, ClipsDescendants = true, Parent = M.brand.zone})
M.brand.text = M.label({Text = "inerva", Font = Enum.Font.BuilderSansBold, TextSize = 21, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(-30, 0), Size = UDim2.fromOffset(70, 32), Parent = M.brand.clip}, "text")

function M.brand.set(open)
	M.tween(M.brand.zone, 0.45, {Size = UDim2.fromOffset(open and 103 or 32, 32)})
	M.tween(M.brand.clip, 0.45, {Size = UDim2.fromOffset(open and 70 or 0, 32)})
	M.tween(M.brand.text, 0.45, {Position = UDim2.fromOffset(open and 0 or -30, 0), TextTransparency = open and 0 or 1})
end

M.connect(M.brand.zone.MouseEnter, function() M.brand.set(true) end)
M.connect(M.brand.zone.MouseLeave, function() M.brand.set(false) end)

M.buttons = M.create("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(134, 30), BackgroundTransparency = 1, Parent = M.top}, {
	M.create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}),
})

function M.button(order)
	local b = M.create("TextButton", {LayoutOrder = order, Size = UDim2.fromOffset(30, 30), Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Parent = M.buttons}, {M.corner(9)})
	M.paint(b, "BackgroundColor3", "card")
	local icon = M.create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Parent = b})
	local press = M.create("UIScale", {Parent = icon})
	M.connect(b.MouseEnter, function() M.tween(b, 0.2, {BackgroundTransparency = 0}) M.tween(press, 0.25, {Scale = 1.18}, Enum.EasingStyle.Back) end)
	M.connect(b.MouseLeave, function() M.tween(b, 0.25, {BackgroundTransparency = 1}) M.tween(press, 0.2, {Scale = 1}) end)
	M.connect(b.MouseButton1Down, function() M.tween(press, 0.1, {Scale = 0.8}) end)
	M.connect(b.MouseButton1Up, function() M.tween(press, 0.3, {Scale = 1}, Enum.EasingStyle.Back) end)
	return b, icon
end

function M.bar(icon, rotation)
	local f = M.create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(14, 2), Rotation = rotation, BorderSizePixel = 0, Parent = icon})
	return M.paint(f, "BackgroundColor3", "accent")
end

M.themeButton, M.themeIcon = M.button(1)
M.half = M.create("Frame", {Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, Parent = M.themeIcon}, {
	M.corner(7),
	M.create("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.499, 0), NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(1, 1)})}),
})
M.paint(M.half, "BackgroundColor3", "accent")
M.ring = M.create("Frame", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Parent = M.themeIcon}, {M.corner(7)})
M.stroke(M.ring, "text", 1.5)

M.minButton, M.minIcon = M.button(2)
M.bar(M.minIcon, 0)

M.fullButton, M.fullIcon = M.button(3)
M.square = M.create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Parent = M.fullIcon}, {M.corner(3)})
M.stroke(M.square, "text", 1.5)

M.closeButton, M.closeIcon = M.button(4)
M.bar(M.closeIcon, 45)
M.bar(M.closeIcon, -45)

M.frame = M.create("Frame", {Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 1, -48), BackgroundTransparency = 1, Parent = M.window})

M.side = M.create("Frame", {Position = UDim2.fromOffset(12, 6), Size = UDim2.new(0, 160, 1, -18), BackgroundTransparency = 1, Parent = M.frame})
M.indicator = M.create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 20), Size = UDim2.new(1, 0, 0, 40), Parent = M.side}, {M.corner(10)})
M.paint(M.indicator, "BackgroundColor3", "card")

M.divider = M.create("Frame", {Position = UDim2.fromOffset(184, 6), Size = UDim2.new(0, 1, 1, -18), BorderSizePixel = 0, Parent = M.frame})
M.paint(M.divider, "BackgroundColor3", "line")

M.content = M.create("Frame", {Position = UDim2.fromOffset(204, 6), Size = UDim2.new(1, -220, 1, -18), BackgroundTransparency = 1, Parent = M.frame})

M.search = M.create("TextBox", {Position = UDim2.fromOffset(1, 1), Size = UDim2.new(1, -2, 0, 30), Text = "", PlaceholderText = "Search", Font = Enum.Font.BuilderSans, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true, Parent = M.content}, {
	M.corner(8),
	M.create("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}),
})
M.paint(M.search, "BackgroundColor3", "card")
M.paint(M.search, "TextColor3", "text")
M.paint(M.search, "PlaceholderColor3", "muted")
M.searchStroke = M.stroke(M.search, "text")
M.searchStroke.Transparency = 1
M.connect(M.search.Focused, function() M.tween(M.searchStroke, 0.25, {Transparency = 0}) end)
M.connect(M.search.FocusLost, function() M.tween(M.searchStroke, 0.25, {Transparency = 1}) end)

M.title = M.label({Text = "Clothing", Font = Enum.Font.BuilderSansBold, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 30), Parent = M.content}, "text")
M.placeholder = M.label({Text = "Items will appear here once the catalog is connected", TextSize = 15, TextWrapped = true, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, -32, 0, 40), Parent = M.content}, "muted")

function M.shape(icon, x, y, w, h, radius, rotation, outline)
	local f = M.create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Rotation = rotation or 0, BorderSizePixel = 0, BackgroundTransparency = outline and 1 or 0, Parent = icon}, {M.corner(radius)})
	if outline then
		return {M.create("UIStroke", {Thickness = 1.6, Parent = f}), "Color"}
	end
	return {f, "BackgroundColor3"}
end

M.icons = {
	Clothing = function(i)
		return {M.shape(i, 10, 11, 10, 13, 2), M.shape(i, 4.5, 7, 5, 8, 1, 45), M.shape(i, 15.5, 7, 5, 8, 1, -45)}
	end,
	Body = function(i)
		return {M.shape(i, 10, 5, 7, 7, 3.5), M.shape(i, 10, 14.5, 14, 8, 3)}
	end,
	Accessories = function(i)
		return {M.shape(i, 4.5, 11, 6, 6, 3, 0, true), M.shape(i, 15.5, 11, 6, 6, 3, 0, true), M.shape(i, 10, 10, 4, 2, 1)}
	end,
	Makeup = function(i)
		return {M.shape(i, 10, 15, 9, 8, 2), M.shape(i, 10, 9, 6, 4, 1), M.shape(i, 10.5, 5, 5, 6, 2, 25)}
	end,
	Emotes = function(i)
		return {M.shape(i, 10, 10, 16, 16, 8, 0, true), M.shape(i, 7, 8, 2, 3, 1), M.shape(i, 13, 8, 2, 3, 1), M.shape(i, 10, 13.5, 8, 2, 1)}
	end,
}

function M.bounce(target)
	local size = M.create("UIScale", {Parent = target})
	local hovering = false
	M.connect(target.MouseEnter, function() hovering = true M.tween(size, 0.25, {Scale = 1.05}, Enum.EasingStyle.Back) end)
	M.connect(target.MouseLeave, function() hovering = false M.tween(size, 0.2, {Scale = 1}) end)
	M.connect(target.MouseButton1Down, function() M.tween(size, 0.08, {Scale = 0.92}) end)
	M.connect(target.MouseButton1Up, function() M.tween(size, 0.3, {Scale = hovering and 1.05 or 1}, Enum.EasingStyle.Back) end)
end

M.tabs, M.active, M.collapsed = {}, 1, false

function M.paintTabs(time)
	for i, tab in ipairs(M.tabs) do
		local color = i == M.active and M.theme.text or M.theme.muted
		M.tween(tab.text, time, {TextColor3 = color})
		for _, part in ipairs(tab.parts) do M.tween(part[1], time, {[part[2]] = color}) end
	end
end

function M.icons.Favorites(parent)
	local star = M.create("TextLabel", {Position = UDim2.fromOffset(0, -1), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Text = "★", Font = Enum.Font.BuilderSansBold, TextSize = 22, Parent = parent})
	return {{star, "TextColor3"}}
end

M.market = {Clothing = true, Body = true, Accessories = true, Makeup = true, Emotes = true, Favorites = true}

for i, name in ipairs({"Clothing", "Body", "Accessories", "Makeup", "Emotes", "Favorites"}) do
	local y = (i - 1) * 46 + 20
	local tab = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ClipsDescendants = true, ZIndex = 2, Parent = M.side})
	local icon = M.create("Frame", {Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Parent = tab})
	local text = M.create("TextLabel", {Position = UDim2.fromOffset(44, 0), Size = UDim2.fromOffset(110, 40), BackgroundTransparency = 1, Text = name, Font = Enum.Font.BuilderSansBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Parent = tab})
	M.tabs[i] = {text = text, parts = M.icons[name](icon)}
	M.bounce(tab)
	M.connect(tab.Activated, function()
		M.active = i
		M.tween(M.indicator, 0.35, {Position = UDim2.new(0.5, 0, 0, y)})
		M.paintTabs(0.25)
		M.title.Text = name
		M.emotes.show(name)
	end)
end
M.paintTabs(0)

M.arrow = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 22, 1, -18), Size = UDim2.fromOffset(32, 32), Text = "", AutoButtonColor = false, Parent = M.side}, {M.corner(9)})
M.paint(M.arrow, "BackgroundColor3", "card")
M.upper = M.create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(16, 13), Size = UDim2.fromOffset(9, 2), Rotation = -45, BorderSizePixel = 0, Parent = M.arrow})
M.lower = M.create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(16, 19), Size = UDim2.fromOffset(9, 2), Rotation = 45, BorderSizePixel = 0, Parent = M.arrow})
M.paint(M.upper, "BackgroundColor3", "accent")
M.paint(M.lower, "BackgroundColor3", "accent")
M.bounce(M.arrow)

M.connect(M.arrow.Activated, function()
	M.collapsed = not M.collapsed
	if M.filters then M.tween(M.filters.caption, 0.2, {TextTransparency = M.collapsed and 1 or 0}) end
	local width = M.collapsed and 44 or 160
	if M.outfits.entry then M.outfits.entry.Text = M.collapsed and "❖" or "❖  Outfits" end
	if M.copy then M.copy.entry.Text = M.collapsed and "❐" or "❐  Copy avatar" end
	if M.studio.entry then M.studio.entry.Text = M.collapsed and "✦" or "✦  Avatar Studio" end
	M.tween(M.side, 0.35, {Size = UDim2.new(0, width, 1, -18)})
	M.tween(M.divider, 0.35, {Position = UDim2.fromOffset(width + 24, 6)})
	M.tween(M.content, 0.35, {Position = UDim2.fromOffset(width + 44, 6), Size = UDim2.new(1, -(width + 60), 1, -18)})
	M.tween(M.upper, 0.35, {Rotation = M.collapsed and 45 or -45})
	M.tween(M.lower, 0.35, {Rotation = M.collapsed and -45 or 45})
	for _, tab in ipairs(M.tabs) do M.tween(tab.text, 0.2, {TextTransparency = M.collapsed and 1 or 0}) end
end)

M.AvatarEditorService = game:GetService("AvatarEditorService")
M.emotes = {cards = {}, animations = {}, token = 0, kind = "Emotes"}

M.emotes.grid = M.create("ScrollingFrame", {Position = UDim2.fromOffset(0, 78), Size = UDim2.new(1, 0, 1, -78), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, Visible = false, Parent = M.content}, {
	M.create("UIGridLayout", {CellSize = UDim2.fromOffset(120, 160), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder}),
	M.create("UIPadding", {PaddingTop = UDim.new(0, 5), PaddingLeft = UDim.new(0, 5), PaddingBottom = UDim.new(0, 8)}),
})
M.paint(M.emotes.grid, "ScrollBarImageColor3", "muted")

M.emotes.panel = M.create("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -1, 0, 79), Size = UDim2.new(0, 220, 1, -80), Visible = false, Parent = M.content}, {M.corner(12)})
M.paint(M.emotes.panel, "BackgroundColor3", "card")
M.emotes.view = M.create("ViewportFrame", {Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 1, -142), BackgroundTransparency = 1, Ambient = Color3.fromRGB(190, 190, 190), Parent = M.emotes.panel})
M.emotes.camera = M.create("Camera", {FieldOfView = 40, Parent = M.emotes.view})
M.emotes.view.CurrentCamera = M.emotes.camera
M.emotes.view.Active = true
M.emotes.orbit = {focus = Vector3.zero, distance = 10, height = 1, yaw = 0}
M.emotes.mode = "Avatar"
M.emotes.modes = {}

function M.emotes.updateCamera()
	local o = M.emotes.orbit
	local offset = Vector3.new(math.sin(o.yaw) * o.distance, o.height, -math.cos(o.yaw) * o.distance)
	M.emotes.camera.CFrame = CFrame.lookAt(o.focus + offset, o.focus)
end

function M.emotes.paintModes()
	for name, b in pairs(M.emotes.modes) do
		local on = M.emotes.mode == name
		b.BackgroundColor3 = on and M.theme.accent or M.theme.line
		b.TextColor3 = on and M.theme.bg or M.theme.muted
	end
end

for i, entry in ipairs({{"Avatar", "My avatar"}, {"Copy", "Clean copy"}}) do
	local b = M.create("TextButton", {Position = UDim2.new((i - 1) * 0.5, i == 1 and 8 or 2, 0, 8), Size = UDim2.new(0.5, -10, 0, 28), Text = entry[2], Font = Enum.Font.BuilderSansBold, TextSize = 14, AutoButtonColor = false, Visible = false, Parent = M.emotes.panel}, {M.corner(8)})
	M.bounce(b)
	M.emotes.modes[entry[1]] = b
	M.connect(b.Activated, function()
		if M.emotes.mode == entry[1] then return end
		M.emotes.mode = entry[1]
		M.emotes.paintModes()
		if M.emotes.selected then M.emotes.preview(M.emotes.selected) end
	end)
end
M.emotes.paintModes()

M.connect(M.emotes.view.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then M.emotes.rotating = true end
end)

M.connect(M.emotes.view.InputChanged, function(input)
	if input.UserInputType == Enum.UserInputType.MouseWheel then
		local o = M.emotes.orbit
		o.distance = math.clamp(o.distance - input.Position.Z * 0.6, 2, 16)
		M.emotes.updateCamera()
	end
end)

M.connect(M.UserInputService.InputChanged, function(input)
	if not M.emotes.rotating then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		M.emotes.orbit.yaw += input.Delta.X * 0.012
		M.emotes.updateCamera()
	end
end)

M.connect(M.UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then M.emotes.rotating = false end
end)

M.emotes.name =M.label({Text = "", Font = Enum.Font.BuilderSansBold, TextSize = 16, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.new(0, 10, 1, -130), Size = UDim2.new(1, -20, 0, 20), Parent = M.emotes.panel}, "text")
M.emotes.info = M.label({Text = "", TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.new(0, 10, 1, -110), Size = UDim2.new(1, -20, 0, 16), Parent = M.emotes.panel}, "muted")

function M.emotes.button(text, x, y, w, callback)
	local b = M.create("TextButton", {Position = UDim2.new(x, 8, 1, y), Size = UDim2.new(w, -16, 0, 30), Text = text, Font = Enum.Font.BuilderSansBold, TextSize = 15, AutoButtonColor = false, Parent = M.emotes.panel}, {M.corner(8)})
	M.paint(b, "BackgroundColor3", "accent")
	M.paint(b, "TextColor3", "bg")
	M.bounce(b)
	M.connect(b.Activated, callback)
	return b
end

function M.emotes.animation(id)
	if M.emotes.animations[id] == nil then
		local ok, result = pcall(function()
			local object = game:GetObjects("rbxassetid://" .. id)[1]
			local animation = object:IsA("Animation") and object or object:FindFirstChildWhichIsA("Animation", true)
			local value = animation.AnimationId
			object:Destroy()
			return value
		end)
		M.emotes.animations[id] = ok and result or false
	end
	return M.emotes.animations[id]
end

function M.emotes.load(animator, animationId)
	local animation = M.create("Animation", {AnimationId = animationId})
	local track = animator:LoadAnimation(animation)
	animation:Destroy()
	track.Priority = Enum.AnimationPriority.Action4
	track:Play()
	return track
end

function M.emotes.stop()
	if M.emotes.track then M.emotes.track:Stop(0.2) end
	M.emotes.track = nil
end

function M.emotes.play()
	local item = M.emotes.selected
	local character = M.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (item and humanoid) then return end
	M.emotes.stop()
	local ok, track = pcall(function()
		local animationId = M.emotes.animation(item.Id)
		if animationId then
			return M.emotes.load(humanoid:FindFirstChildOfClass("Animator"), animationId)
		end
		local description = humanoid:FindFirstChildOfClass("HumanoidDescription")
		description:AddEmote(item.Name, item.Id)
		local success, result = humanoid:PlayEmoteAndGetAnimTrackById(item.Id)
		return success and result or nil
	end)
	M.emotes.track = ok and track or nil
	M.emotes.playing = item.Name
	M.emotes.info.Text = M.emotes.track and "Playing" or "This game blocks this emote"
end

function M.emotes.clearPreview()
	M.emotes.previewToken = (M.emotes.previewToken or 0) + 1
	if M.emotes.world then M.emotes.world:Destroy() end
	M.emotes.world = nil
end

function M.emotes.preview(item)
	M.emotes.selected = item
	M.emotes.clearPreview()
	local current = M.emotes.previewToken
	M.emotes.panel.Visible = true
	M.tween(M.emotes.grid, 0.3, {Size = UDim2.new(1, -228, 1, -78)})
	M.emotes.name.Text = item.Name
	M.emotes.info.Text = "Loading preview..."
	local clothing = item.kind == "Clothing"
	local body = item.kind == "Body"
	local makeup = item.kind == "Makeup"
	local bundle = item.ItemType == "Bundle" and not clothing and not body and not makeup
	local accessory = item.kind == "Accessories"
	local hair = body and item.sub == "Hair"
	local bodyBundle = body and not hair
	local tryOn = accessory or clothing or hair or makeup
	M.emotes.main.Text = bundle and "Equip" or (tryOn or bodyBundle) and "Wear" or "Play"
	M.emotes.second.Text = bundle and "Reset" or (tryOn or bodyBundle) and "Remove" or "Stop"
	for _, b in pairs(M.emotes.modes) do b.Visible = tryOn end
	M.emotes.view.Position = UDim2.fromOffset(8, tryOn and 44 or 8)
	M.emotes.view.Size = UDim2.new(1, -16, 1, tryOn and -178 or -142)
	M.emotes.orbit.yaw = 0
	task.spawn(function()
		if bodyBundle then
			M.body.preview(item, current)
			return
		end
		local data = bundle and M.packs.data(item.Id)
		local pieces = clothing and M.clothing.pieces(item)
		local animationId = not (bundle or tryOn) and M.emotes.animation(item.Id)
		local character = M.player.Character
		if current ~= M.emotes.previewToken or not character then return end
		local archivable = character.Archivable
		character.Archivable = true
		local clone = character:Clone()
		character.Archivable = archivable
		for _, object in ipairs(clone:GetDescendants()) do
			if object:IsA("LuaSourceContainer") or object:IsA("Sound") then object:Destroy() end
		end
		if tryOn then
			local remove = {}
			local copy = M.emotes.mode == "Copy"
			for _, object in ipairs(clone:GetChildren()) do
				local mine = object:GetAttribute("MinervaId") == item.Id
				if object:IsA("Tool") then
					if accessory and (mine or copy) then table.insert(remove, object) end
				elseif object:IsA("Accessory") then
					local isClothes = M.clothing.types[object.AccessoryType.Name] == true
					local isHair = object.AccessoryType == Enum.AccessoryType.Hair
					if accessory and (mine or (copy and not isHair and not isClothes)) then
						table.insert(remove, object)
					elseif clothing and (mine or (copy and isClothes)) then
						table.insert(remove, object)
					elseif hair and (mine or isHair or (copy and not isClothes)) then
						table.insert(remove, object)
					end
				elseif object:IsA("Clothing") or object:IsA("ShirtGraphic") then
					if clothing and (mine or copy) then table.insert(remove, object) end
				end
			end
			for _, object in ipairs(remove) do object:Destroy() end
		end
		local root = clone:FindFirstChild("HumanoidRootPart")
		local humanoid = clone:FindFirstChildOfClass("Humanoid")
		if not (root and humanoid) then clone:Destroy() return end
		root.Anchored = true
		clone:PivotTo(CFrame.new())
		M.emotes.world = M.create("WorldModel", {Parent = M.emotes.view}, {clone})
		local orbit = M.emotes.orbit
		orbit.focus, orbit.distance, orbit.height = Vector3.new(0, -0.3, 0), 10, 1.3
		M.emotes.updateCamera()
		if makeup then
			local pieces = M.makeup.pieces(item)
			if current ~= M.emotes.previewToken or not clone.Parent then return end
			local head, shown = clone:FindFirstChild("Head"), 0
			if M.emotes.mode == "Copy" then
				for _, object in ipairs(clone:GetDescendants()) do
					if M.makeup.existing(object) then object:Destroy() end
				end
			end
			for _, template in ipairs(pieces) do
				local piece = M.accessories.make(template)
				if piece:IsA("Decal") and head then
					piece.Parent = head
					shown += 1
				elseif piece:IsA("Accessory") and M.accessories.show(clone, piece) then
					shown += 1
				else
					piece:Destroy()
				end
			end
			if head then
				orbit.focus, orbit.distance, orbit.height = head.Position, 3.5, 0.1
				M.emotes.updateCamera()
			end
			M.emotes.info.Text = shown > 0 and (item.CreatorName and "by " .. item.CreatorName or "Makeup preview") or "Preview unavailable"
			return
		end
		if clothing then
			if current ~= M.emotes.previewToken or not clone.Parent then return end
			local shown, view = 0, nil
			for _, template in ipairs(pieces) do
				local piece = M.accessories.make(template)
				if piece:IsA("Accessory") then
					if M.accessories.show(clone, piece) then
						shown += 1
						view = view or M.clothing.views[piece.AccessoryType.Name]
					else
						piece:Destroy()
					end
				elseif piece:IsA("Clothing") or piece:IsA("ShirtGraphic") then
					for _, old in ipairs(clone:GetChildren()) do
						if old.ClassName == piece.ClassName then old:Destroy() end
					end
					piece.Parent = clone
					shown += 1
					view = view or M.clothing.views[piece.ClassName] or M.clothing.views[piece.Name]
				else
					piece:Destroy()
				end
			end
			if shown > 0 then
				view = view or {0.7, 8}
				orbit.focus, orbit.distance, orbit.height = Vector3.new(0, view[1], 0), view[2], 0.4
				M.emotes.updateCamera()
			end
			M.emotes.info.Text = shown > 0 and ("by " .. (item.CreatorName or "Unknown")) or "Preview unavailable"
			return
		end
		if accessory or hair then
			local template = M.accessories.template(item.Id)
			if current ~= M.emotes.previewToken or not clone.Parent then return end
			local piece = template and M.accessories.make(template)
			local handle = piece and M.accessories.show(clone, piece)
			if handle then
				orbit.focus = handle.Position
				orbit.distance = math.clamp(handle.Size.Magnitude * 2.5, 5, 10)
				orbit.height = 0.4
				orbit.yaw = (handle.Position.Z - root.Position.Z) > 0.3 and math.pi or 0
				M.emotes.updateCamera()
			elseif piece then
				piece:Destroy()
			end
			M.emotes.info.Text = handle and ("by " .. (item.CreatorName or "Unknown")) or "Preview unavailable"
			return
		end
		if data then
			M.packs.cycle(humanoid, data, current)
			return
		end
		local ok = animationId and pcall(function()
			M.emotes.load(humanoid:FindFirstChildOfClass("Animator"), animationId).Looped = true
		end)
		M.emotes.info.Text = ok and ("by " .. (item.CreatorName or "Unknown")) or "Preview unavailable"
	end)
end

M.emotes.main = M.emotes.button("Play", 0, -84, 0.65, function()
	local item = M.emotes.selected
	if item and item.kind == "Makeup" then
		M.makeup.wear()
	elseif item and item.kind == "Body" then
		M.body.wear()
	elseif item and item.kind == "Clothing" then
		M.clothing.wear()
	elseif item and item.ItemType == "Bundle" then
		M.packs.equip()
	elseif item and item.kind == "Accessories" then
		M.accessories.wear()
	else
		M.emotes.play()
	end
end)
M.emotes.second = M.emotes.button("Stop", 0.65, -84, 0.35, function()
	local item = M.emotes.selected
	if item and item.kind == "Makeup" then
		M.makeup.remove()
	elseif item and item.kind == "Body" then
		M.body.remove()
	elseif item and item.kind == "Clothing" then
		M.clothing.remove()
	elseif item and item.ItemType == "Bundle" then
		M.packs.reset()
		M.emotes.info.Text = "Default animations"
	elseif item and item.kind == "Accessories" then
		M.accessories.remove()
	else
		M.emotes.stop()
	end
end)
M.emotes.button("Close", 0, -46, 1, function()
	M.emotes.clearPreview()
	M.emotes.panel.Visible = false
	M.tween(M.emotes.grid, 0.3, {Size = UDim2.new(1, 0, 1, -78)})
end)

function M.emotes.repaint()
	if M.filters then M.filters.refresh() end
	M.emotes.paintModes()
	for _, card in ipairs(M.emotes.cards) do
		card.frame.BackgroundColor3 = M.theme.card
		card.line.Color = M.theme.text
		if card.text then card.text.TextColor3 = M.theme.text end
	end
end

function M.emotes.card(order)
	local cell = M.create("Frame", {BackgroundTransparency = 1, LayoutOrder = order, Parent = M.emotes.grid})
	local frame = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(1, 1), Text = "", AutoButtonColor = false, BackgroundColor3 = M.theme.card, Parent = cell}, {M.corner(12)})
	local line = M.create("UIStroke", {Color = M.theme.text, Transparency = 1, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = frame})
	local card = {cell = cell, frame = frame, line = line}
	card.pulse = M.TweenService:Create(frame, TweenInfo.new(0.7, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {BackgroundTransparency = 0.6})
	card.pulse:Play()
	table.insert(M.emotes.cards, card)
	return card
end

function M.emotes.fill(card, item, delay)
	card.pulse:Cancel()
	card.frame.BackgroundTransparency = 0
	local size = M.create("UIScale", {Scale = 0.6, Parent = card.frame})
	local image = M.create("ImageLabel", {Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(104, 104), BackgroundTransparency = 1, ImageTransparency = 1, Image = "rbxthumb://type=" .. (item.ItemType == "Bundle" and "BundleThumbnail" or "Asset") .. "&id=" .. item.Id .. "&w=150&h=150", Parent = card.frame})
	card.text = M.create("TextLabel", {Position = UDim2.fromOffset(8, 116), Size = UDim2.new(1, -16, 0, 36), BackgroundTransparency = 1, Text = item.Name, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.BuilderSansBold, TextSize = 14, TextColor3 = M.theme.text, Parent = card.frame})
	task.delay(delay, function()
		M.tween(size, 0.4, {Scale = 1}, Enum.EasingStyle.Back)
		M.tween(image, 0.5, {ImageTransparency = 0})
	end)
	card.frame.MouseEnter:Connect(function() M.tween(size, 0.2, {Scale = 1.05}) M.tween(card.line, 0.2, {Transparency = 0}) end)
	card.frame.MouseLeave:Connect(function() M.tween(size, 0.2, {Scale = 1}) M.tween(card.line, 0.2, {Transparency = 1}) end)
	card.frame.Activated:Connect(function() M.emotes.preview(item) end)
	local star = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -18, 0, 18), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = M.theme.bg, Text = M.studio.listed("Favorite", item.Id) and "★" or "☆", TextColor3 = M.theme.text, Font = Enum.Font.BuilderSansBold, TextSize = 18, AutoButtonColor = false, ZIndex = 3, Parent = card.frame}, {M.corner(8)})
	M.bounce(star)
	star.Activated:Connect(function()
		star.Text = M.studio.favorite(item) and "★" or "☆"
		if M.emotes.kind == "Favorites" then M.emotes.page(true) end
	end)
	M.settings.track(card.frame)
end

function M.emotes.page(reset)
	if M.emotes.busy and not reset then return end
	if reset then
		M.emotes.token += 1
		for _, card in ipairs(M.emotes.cards) do card.cell:Destroy() end
		table.clear(M.emotes.cards)
		M.emotes.pages = nil
		M.emotes.grid.CanvasPosition = Vector2.zero
	elseif not M.emotes.pages or M.emotes.pages.IsFinished then
		return
	end
	M.emotes.busy = true
	local token, first, kind = M.emotes.token, #M.emotes.cards, M.emotes.kind
	local sub = kind == "Body" and M.body.spec(M.filters.applied.category)[1] or nil
	for i = 1, 12 do M.emotes.card(first + i) end
	task.spawn(function()
		local pages = M.emotes.pages
		local ok, items = pcall(function()
			if reset then
				if kind == "Favorites" then
					local found, text = {}, string.lower(M.search.Text)
					for _, saved in ipairs(M.studio.library.Favorite) do
						if string.find(string.lower((saved.Name or "") .. " " .. saved.Id), text, 1, true) then table.insert(found, table.clone(saved)) end
					end
					return found
				end
				local direct = not (kind == "Makeup" and not M.makeup.spec(M.filters.applied.category)[2]) and M.id.lookup(M.search.Text)
				if direct then return direct end
				local params = CatalogSearchParams.new()
				local applied = M.filters.applied
				local spec
				if kind == "Makeup" then
					local entry = M.makeup.spec(applied.category)
					if not entry[2] then
						local id = M.assetId(M.search.Text)
						if not id then return {} end
						local details = M.AssetService:GetBundleDetailsAsync(id)
						return {{Id = id, Name = details.Name, ItemType = "Bundle"}}
					end
					params.AssetTypes = M.clothing.enums({entry[2]})
				elseif kind == "Accessories" then
					params.AssetTypes = M.accessories.typesFor(applied.category)
				elseif kind == "Clothing" or kind == "Body" then
					spec = (kind == "Clothing" and M.clothing or M.body).spec(applied.category)
					if spec.bundle then
						params.BundleTypes = {Enum.BundleType[spec.bundle]}
					else
						params.AssetTypes = M.clothing.enums(spec.types)
					end
				elseif applied.packs then
					params.BundleTypes = {Enum.BundleType.Animations}
				else
					params.AssetTypes = {Enum.AvatarAssetType.EmoteAnimation}
				end
				params.SortType = Enum.CatalogSortType[applied.sort]
				if applied.creator ~= "" then params.CreatorName = applied.creator end
				if applied.min > 0 then params.MinPrice = applied.min end
				if applied.max ~= M.filters.limit then params.MaxPrice = applied.max end
				params.SearchKeyword = string.gsub((spec and spec.keyword and (spec.keyword .. " ") or "") .. M.search.Text, "%s+$", "")
				params.Limit = 30
				pages = M.AvatarEditorService:SearchCatalog(params)
				if spec and spec.bundle and #spec.types > 0 and #pages:GetCurrentPage() == 0 then
					params.BundleTypes = {}
					params.AssetTypes = M.clothing.enums(spec.types)
					pages = M.AvatarEditorService:SearchCatalog(params)
				end
			else
				pages:AdvanceToNextPageAsync()
			end
			return pages:GetCurrentPage()
		end)
		if token ~= M.emotes.token then return end
		items = ok and items or {}
		for _, item in ipairs(items) do
			if not item.kind then item.kind, item.sub = kind, sub end
		end
		M.emotes.pages = ok and pages or M.emotes.pages
		for i = 1, math.max(#items, 12) do
			local card = M.emotes.cards[first + i] or M.emotes.card(first + i)
			if items[i] then
				M.emotes.fill(card, items[i], (i - 1) % 12 * 0.04)
			else
				card.pulse:Cancel()
				card.cell:Destroy()
			end
		end
		for i = #M.emotes.cards, 1, -1 do
			if not M.emotes.cards[i].cell.Parent then table.remove(M.emotes.cards, i) end
		end
		M.emotes.failed = not ok
		M.placeholder.Text = not ok and "Catalog is unavailable, press Enter to retry" or (kind == "Makeup" and M.filters.applied.category == "Looks") and "Paste a Look link or ID into Search and press Enter" or kind == "Favorites" and "Press ☆ on an item to add it here" or "Nothing found"
		M.placeholder.Visible = #M.emotes.cards == 0
		M.emotes.busy = false
	end)
end

function M.emotes.show(name)
	local visible = M.market[name] == true
	if visible and M.emotes.kind ~= name then
		M.emotes.kind = name
		if name ~= "Favorites" then M.filters.fix(name) end
		M.emotes.query = nil
		M.emotes.clearPreview()
		M.emotes.panel.Visible = false
		M.emotes.grid.Size = UDim2.new(1, 0, 1, -78)
	end
	M.emotes.grid.Visible = visible
	M.filters.open.Visible = visible and name ~= "Favorites"
	if visible then M.title.Text = (name == "Emotes" and M.filters.applied.packs) and "Animation Packs" or name end
	M.emotes.panel.Visible = visible and M.emotes.world ~= nil
	M.placeholder.Visible = not visible or (not M.emotes.busy and #M.emotes.cards == 0)
	if not visible then
		M.placeholder.Text = "Items will appear here once the catalog is connected"
	elseif #M.emotes.cards == 0 or M.emotes.query ~= M.search.Text then
		M.emotes.query = M.search.Text
		M.placeholder.Visible = false
		M.emotes.page(true)
	end
end

M.connect(M.search.FocusLost, function(enter)
	local tabName = M.tabs[M.active].text.Text
	if M.market[tabName] and (M.emotes.query ~= M.search.Text or (enter and M.emotes.failed)) then
		M.emotes.query = M.search.Text
		M.placeholder.Visible = false
		M.emotes.page(true)
	end
end)

M.connect(M.emotes.grid:GetPropertyChangedSignal("CanvasPosition"), function()
	local grid = M.emotes.grid
	if grid.CanvasPosition.Y + grid.AbsoluteWindowSize.Y >= grid.AbsoluteCanvasSize.Y - 60 then M.emotes.page(false) end
end)


M.gui.Destroying:Connect(function()
	M.emotes.token += 1
	M.emotes.stop()
end)

M.profile = {open = false, invite = "https://discord.com/invite/BftNnxefUE"}

function M.profile.avatar(parent, x, y, size)
	local image = M.create("ImageLabel", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(size, size), BorderSizePixel = 0, Image = "rbxthumb://type=AvatarHeadShot&id=" .. M.player.UserId .. "&w=150&h=150", Parent = parent}, {
		M.create("UICorner", {CornerRadius = UDim.new(1, 0)}),
	})
	M.paint(image, "BackgroundColor3", "line")
end

M.profile.chip = M.create("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -152, 0.5, 0), Size = UDim2.fromOffset(160, 34), Text = "", AutoButtonColor = false, Parent = M.top}, {M.corner(10)})
M.paint(M.profile.chip, "BackgroundColor3", "card")
M.profile.avatar(M.profile.chip, 5, 4, 26)
M.label({Text = M.player.DisplayName, Font = Enum.Font.BuilderSansBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(38, 0), Size = UDim2.new(1, -46, 1, 0), Parent = M.profile.chip}, "text")
M.bounce(M.profile.chip)

M.profile.menu = M.create("Frame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -152, 0, 48), Size = UDim2.fromOffset(220, 114), Active = true, Visible = false, ZIndex = 5, Parent = M.window}, {M.corner(12)})
M.paint(M.profile.menu, "BackgroundColor3", "card")
M.stroke(M.profile.menu, "line")
M.profile.scale = M.create("UIScale", {Scale = 0.85, Parent = M.profile.menu})
M.profile.avatar(M.profile.menu, 12, 12, 38)
M.label({Text = M.player.DisplayName, Font = Enum.Font.BuilderSansBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(60, 13), Size = UDim2.new(1, -70, 0, 20), Parent = M.profile.menu}, "text")
M.label({Text = "@" .. M.player.Name, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(60, 33), Size = UDim2.new(1, -70, 0, 16), Parent = M.profile.menu}, "muted")
M.paint(M.create("Frame", {Position = UDim2.fromOffset(10, 61), Size = UDim2.new(1, -20, 0, 1), BorderSizePixel = 0, Parent = M.profile.menu}), "BackgroundColor3", "line")

M.profile.discord = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 88), Size = UDim2.new(1, -20, 0, 34), Text = "Join Discord", Font = Enum.Font.BuilderSansBold, TextSize = 15, AutoButtonColor = false, Parent = M.profile.menu}, {M.corner(8)})
M.paint(M.profile.discord, "BackgroundColor3", "accent")
M.paint(M.profile.discord, "TextColor3", "bg")
M.bounce(M.profile.discord)

function M.profile.set(state)
	M.profile.open = state
	if state then M.profile.menu.Visible = true end
	M.tween(M.profile.scale, 0.25, {Scale = state and 1 or 0.85}, state and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
	if not state then M.profile.menu.Visible = false end
end

function M.profile.inside(object, point)
	local from, size = object.AbsolutePosition, object.AbsoluteSize
	return point.X >= from.X and point.Y >= from.Y and point.X <= from.X + size.X and point.Y <= from.Y + size.Y
end

M.connect(M.profile.chip.Activated, function() M.profile.set(not M.profile.open) end)

function M.profile.launch()
	local send = request or http_request or (syn and syn.request) or (http and http.request)
	if not send then return false end
	local http = game:GetService("HttpService")
	local body = http:JSONEncode({cmd = "INVITE_BROWSER", nonce = http:GenerateGUID(false), args = {code = string.match(M.profile.invite, "[^/]+$")}})
	for port = 6463, 6472 do
		local ok, response = pcall(send, {Url = "http://127.0.0.1:" .. port .. "/rpc?v=1", Method = "POST", Headers = {["Content-Type"] = "application/json", Origin = "https://discord.com"}, Body = body})
		if ok and response and response.StatusCode == 200 then return true end
	end
	return false
end

M.connect(M.profile.discord.Activated, function()
	if M.profile.joining then return end
	M.profile.joining = true
	M.profile.discord.Text = "Opening Discord..."
	local copy = setclipboard or toclipboard
	local copied = copy ~= nil and pcall(copy, M.profile.invite)
	M.profile.discord.Text = M.profile.launch() and "Check your Discord" or copied and "Link copied!" or "discord.gg/" .. string.match(M.profile.invite, "[^/]+$")
	task.delay(2, function()
		M.profile.discord.Text = "Join Discord"
		M.profile.joining = false
	end)
end)

M.connect(M.UserInputService.InputBegan, function(input)
	if not M.profile.open then return end
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
	if not (M.profile.inside(M.profile.menu, input.Position) or M.profile.inside(M.profile.chip, input.Position)) then M.profile.set(false) end
end)

M.connect(M.minButton.Activated, function() M.profile.set(false) end)

M.clothing = {
	worn = {},
	hidden = {},
	types = {TShirt = true, Shirt = true, Pants = true, Jacket = true, Sweater = true, Shorts = true, DressSkirt = true, LeftShoe = true, RightShoe = true},
	parts = {
		Shirt = {"UpperTorso", "Torso"}, TShirt = {"UpperTorso", "Torso"}, Sweater = {"UpperTorso", "Torso"}, Jacket = {"UpperTorso", "Torso"},
		Pants = {"LowerTorso", "Torso"}, Shorts = {"LowerTorso", "Torso"}, DressSkirt = {"LowerTorso", "Torso"},
		LeftShoe = {"LeftFoot", "Left Leg"}, RightShoe = {"RightFoot", "Right Leg"},
	},
	views = {
		Shirt = {0.7, 8}, TShirt = {0.7, 8}, Sweater = {0.7, 8}, Jacket = {0.7, 8}, ShirtGraphic = {0.7, 8},
		Pants = {-1.3, 8}, Shorts = {-1.3, 8}, DressSkirt = {-1.1, 8},
		LeftShoe = {-2.6, 6}, RightShoe = {-2.6, 6},
	},
}
M.clothing.categories = {
	{"All", types = {"ShirtAccessory", "TShirtAccessory", "SweaterAccessory", "JacketAccessory", "PantsAccessory", "DressSkirtAccessory", "ShortsAccessory", "Shirt", "TShirt", "Pants"}},
	{"Shirts", types = {"ShirtAccessory"}},
	{"T-shirts", types = {"TShirtAccessory"}},
	{"Sweaters", types = {"SweaterAccessory"}},
	{"Jackets", types = {"JacketAccessory"}},
	{"Pants", types = {"PantsAccessory"}},
	{"Dresses & Skirts", types = {"DressSkirtAccessory"}},
	{"Bodysuits", types = {"ShirtAccessory", "TShirtAccessory", "SweaterAccessory", "JacketAccessory", "PantsAccessory"}, keyword = "bodysuit"},
	{"Shorts", types = {"ShortsAccessory"}},
	{"Shoes", bundle = "Shoes", types = {"LeftShoeAccessory", "RightShoeAccessory"}},
	{"Classic Shirts", types = {"Shirt"}},
	{"Classic T-Shirts", types = {"TShirt"}},
	{"Classic Pants", types = {"Pants"}},
}

M.body = {
	worn = {},
	pieces = {},
	loading = {},
	pending = {},
	hooks = {},
	hidden = {},
	cache = {},
}
M.body.categories = {
	{"Hair", types = {"HairAccessory"}},
	{"Heads", bundle = "DynamicHead", types = {"DynamicHead"}},
	{"Full bodies", bundle = "BodyParts", types = {}},
}

M.makeup = {worn = {}, hidden = {}, cache = {}, order = 1}
M.makeup.categories = {
	{"Looks"}, {"Eyes", "EyeMakeup"}, {"Lips", "LipMakeup"}, {"Face", "FaceMakeup"},
	{"Eyelashes", "EyelashAccessory"}, {"Eyebrows", "EyebrowAccessory"},
}

M.filters = {limit = 1000, paints = {}}
M.filters.sorts = {
	{"Relevance", "Relevance"}, {"Popular", "Bestselling"}, {"Favorites", "MostFavorited"},
	{"Newest", "RecentlyCreated"}, {"Price: Low", "PriceLowToHigh"}, {"Price: High", "PriceHighToLow"},
}

M.filters.categories = {
	{"All"}, {"Head", "Hat"}, {"Face", "FaceAccessory"}, {"Neck", "NeckAccessory"}, {"Shoulder", "ShoulderAccessory"},
	{"Front", "FrontAccessory"}, {"Back", "BackAccessory"}, {"Waist", "WaistAccessory"}, {"Gear", "Gear"},
}

function M.filters.default()
	return {packs = false, category = "All", creator = "", sort = "Relevance", min = 0, max = M.filters.limit}
end

M.filters.applied = M.filters.default()
M.filters.draft = M.filters.default()

function M.filters.fix(kind, target)
	target = target or M.filters.applied
	local list = kind == "Makeup" and M.makeup.categories or kind == "Clothing" and M.clothing.categories or kind == "Body" and M.body.categories or M.filters.categories
	for _, entry in ipairs(list) do
		if entry[1] == target.category then return end
	end
	target.category = list[kind == "Makeup" and 2 or 1][1]
end

M.filters.open = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 1, -62), Size = UDim2.new(1, 0, 0, 36), Text = "", AutoButtonColor = false, ClipsDescendants = true, Visible = false, Parent = M.side}, {M.corner(10)})
M.paint(M.filters.open, "BackgroundColor3", "card")
M.bounce(M.filters.open)
for i, x in ipairs({27, 17, 23}) do
	local y = 12 + (i - 1) * 6
	M.paint(M.create("Frame", {Position = UDim2.fromOffset(13, y), Size = UDim2.fromOffset(18, 2), BorderSizePixel = 0, Parent = M.filters.open}), "BackgroundColor3", "muted")
	M.paint(M.create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y + 1), Size = UDim2.fromOffset(5, 5), BorderSizePixel = 0, Parent = M.filters.open}, {M.corner(3)}), "BackgroundColor3", "accent")
end
M.filters.caption = M.label({Text = "Filters", Font = Enum.Font.BuilderSansBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(44, 0), Size = UDim2.fromOffset(100, 36), Parent = M.filters.open}, "text")

M.filters.shade = M.create("TextButton", {Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 1, -48), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false, ZIndex = 6, Parent = M.window})
M.filters.box = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.47), Size = UDim2.fromOffset(380, 444), Text = "", AutoButtonColor = false, Parent = M.filters.shade}, {M.corner(14)})
M.paint(M.filters.box, "BackgroundColor3", "bg")
M.stroke(M.filters.box, "line")
M.filters.scale = M.create("UIScale", {Scale = 0.85, Parent = M.filters.box})
M.filters.rest = M.create("Frame", {Size = UDim2.new(0, 380, 1, 0), BackgroundTransparency = 1, Parent = M.filters.box})

function M.filters.heading(text, y, parent)
	return M.label({Text = text, Font = Enum.Font.BuilderSansBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(16, y), Size = UDim2.new(1, -32, 0, 18), Parent = parent or M.filters.rest}, "text")
end

function M.filters.choice(text, position, size, selected, pick, parent)
	local b = M.create("TextButton", {Position = position, Size = size, Text = text, Font = Enum.Font.BuilderSansBold, TextSize = 14, AutoButtonColor = false, Parent = parent or M.filters.rest}, {M.corner(8)})
	table.insert(M.filters.paints, function()
		local on = selected()
		b.BackgroundColor3 = on and M.theme.accent or M.theme.card
		b.TextColor3 = on and M.theme.bg or M.theme.muted
	end)
	M.connect(b.Activated, function()
		pick()
		M.filters.refresh()
	end)
	return b
end

function M.filters.input(x)
	local box = M.create("TextBox", {Position = UDim2.new(x, 16, 0, 294), Size = UDim2.new(0.5, -20, 0, 30), Text = "", Font = Enum.Font.BuilderSans, TextSize = 15, ClearTextOnFocus = false, Parent = M.filters.rest}, {M.corner(8)})
	M.paint(box, "BackgroundColor3", "card")
	M.paint(box, "TextColor3", "text")
	return box
end

M.filters.typeItems = {M.filters.heading("Type", 14, M.filters.box)}
for i, name in ipairs({"Emotes", "Animation Packs"}) do
	table.insert(M.filters.typeItems, M.filters.choice(name, UDim2.new((i - 1) * 0.5, i == 1 and 16 or 4, 0, 38), UDim2.new(0.5, -20, 0, 32), function() return M.filters.draft.packs == (i == 2) end, function() M.filters.draft.packs = i == 2 end, M.filters.box))
end

M.filters.categoryItems = {M.filters.heading("Category", 14, M.filters.box)}
for i, entry in ipairs(M.filters.categories) do
	local column, row = (i - 1) % 5, math.floor((i - 1) / 5)
	local b = M.filters.choice(entry[1], UDim2.fromOffset(16 + column * 69, 36 + row * 34), UDim2.fromOffset(65, 30), function() return M.filters.draft.category == entry[1] end, function() M.filters.draft.category = entry[1] end, M.filters.box)
	b.TextSize = 13
	table.insert(M.filters.categoryItems, b)
end

M.filters.bodyItems = {M.filters.heading("Category", 14, M.filters.box)}
for i, entry in ipairs(M.body.categories) do
	local b = M.filters.choice(entry[1], UDim2.fromOffset(16 + (i - 1) * 116, 38), UDim2.fromOffset(112, 32), function() return M.filters.draft.category == entry[1] end, function() M.filters.draft.category = entry[1] end, M.filters.box)
	b.Visible = false
	table.insert(M.filters.bodyItems, b)
end
M.filters.bodyItems[1].Visible = false

M.filters.makeupItems = {M.filters.heading("Category", 14, M.filters.box)}
for i, entry in ipairs(M.makeup.categories) do
	local b = M.filters.choice(entry[1], UDim2.fromOffset(16 + (i - 1) % 3 * 116, 38 + math.floor((i - 1) / 3) * 36), UDim2.fromOffset(112, 32), function() return M.filters.draft.category == entry[1] end, function() M.filters.draft.category = entry[1] end, M.filters.box)
	table.insert(M.filters.makeupItems, b)
end
for _, item in ipairs(M.filters.makeupItems) do item.Visible = false end

M.filters.side = M.create("Frame", {Position = UDim2.fromOffset(380, 0), Size = UDim2.new(0, 300, 1, 0), BackgroundTransparency = 1, Visible = false, Parent = M.filters.box})
M.paint(M.create("Frame", {Position = UDim2.fromOffset(0, 14), Size = UDim2.new(0, 1, 1, -28), BorderSizePixel = 0, Parent = M.filters.side}), "BackgroundColor3", "line")
M.filters.heading("Category", 14, M.filters.side)
for i, entry in ipairs(M.clothing.categories) do
	local column, row = (i - 1) % 2, math.floor((i - 1) / 2)
	local b = M.filters.choice(entry[1], UDim2.fromOffset(16 + column * 140, 40 + row * 36), UDim2.fromOffset(134, 30), function() return M.filters.draft.category == entry[1] end, function() M.filters.draft.category = entry[1] end, M.filters.side)
	b.TextSize = 13
end

M.filters.heading("Sort by", 82)
for i, entry in ipairs(M.filters.sorts) do
	local column, row = (i - 1) % 3, math.floor((i - 1) / 3)
	M.filters.choice(entry[1], UDim2.fromOffset(16 + column * 118, 106 + row * 38), UDim2.fromOffset(112, 32), function() return M.filters.draft.sort == entry[2] end, function() M.filters.draft.sort = entry[2] end)
end

M.filters.heading("Price (Robux)", 192)
M.filters.track = M.create("Frame", {Position = UDim2.fromOffset(26, 246), Size = UDim2.new(1, -52, 0, 4), BorderSizePixel = 0, Parent = M.filters.rest}, {M.corner(2)})
M.paint(M.filters.track, "BackgroundColor3", "line")
M.filters.range = M.create("Frame", {BorderSizePixel = 0, Parent = M.filters.track})
M.paint(M.filters.range, "BackgroundColor3", "accent")

function M.filters.knob(key)
	local knob = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(20, 20), Text = "", AutoButtonColor = false, Parent = M.filters.track}, {M.corner(10)})
	M.paint(knob, "BackgroundColor3", "accent")
	M.connect(knob.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then M.filters.dragging = key end
	end)
	return knob
end

M.filters.low = M.filters.knob("min")
M.filters.high = M.filters.knob("max")
M.filters.heading("Creator", 334)
M.filters.creator = M.create("TextBox", {Position = UDim2.fromOffset(16, 356), Size = UDim2.new(1, -32, 0, 30), Text = "", PlaceholderText = "Search by creator name", Font = Enum.Font.BuilderSans, TextSize = 15, ClearTextOnFocus = false, Parent = M.filters.rest}, {M.corner(8)})
M.paint(M.filters.creator, "BackgroundColor3", "card")
M.paint(M.filters.creator, "TextColor3", "text")
M.paint(M.filters.creator, "PlaceholderColor3", "muted")
M.filters.minBox = M.filters.input(0)
M.filters.maxBox = M.filters.input(0.5)

function M.filters.refresh()
	local draft = M.filters.draft
	for _, paint in ipairs(M.filters.paints) do paint() end
	local a = math.clamp(draft.min / M.filters.limit, 0, 1)
	local b = math.clamp(draft.max / M.filters.limit, 0, 1)
	M.filters.low.Position = UDim2.fromScale(a, 0.5)
	M.filters.high.Position = UDim2.fromScale(b, 0.5)
	M.filters.range.Position = UDim2.fromScale(a, 0)
	M.filters.range.Size = UDim2.fromScale(math.max(b - a, 0), 1)
	M.filters.creator.Text = draft.creator
	M.filters.minBox.Text = "Min: " .. draft.min
	M.filters.maxBox.Text = draft.max == M.filters.limit and "Max: any" or "Max: " .. draft.max
end

function M.filters.typed(box, key)
	M.connect(box.Focused, function() box.Text = "" end)
	M.connect(box.FocusLost, function()
		local value = tonumber((string.gsub(box.Text, "%D", "")))
		if value then
			local draft = M.filters.draft
			draft[key] = math.min(value, 1000000)
			if draft.min > draft.max then draft[key == "min" and "max" or "min"] = draft[key] end
		end
		M.filters.refresh()
	end)
end

M.connect(M.filters.creator.FocusLost, function() M.filters.draft.creator = M.filters.creator.Text end)
M.filters.typed(M.filters.minBox, "min")
M.filters.typed(M.filters.maxBox, "max")

M.connect(M.UserInputService.InputChanged, function(input)
	local key = M.filters.dragging
	if not key or (input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch) then return end
	local alpha = math.clamp((input.Position.X - M.filters.track.AbsolutePosition.X) / M.filters.track.AbsoluteSize.X, 0, 1)
	local value = math.round(alpha * M.filters.limit / 5) * 5
	local draft = M.filters.draft
	draft[key] = key == "min" and math.min(value, draft.max) or math.max(value, draft.min)
	M.filters.refresh()
end)

M.connect(M.UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then M.filters.dragging = nil end
end)

function M.filters.set(state)
	M.filters.dragging = nil
	if state then
		M.filters.owner = nil
		M.filters.shade.Parent = M.window
		M.filters.draft = table.clone(M.filters.applied)
		M.filters.refresh()
		local accessories, clothing, body = M.emotes.kind == "Accessories", M.emotes.kind == "Clothing", M.emotes.kind == "Body"
		for _, item in ipairs(M.filters.typeItems) do item.Visible = not (accessories or clothing or body or M.emotes.kind == "Makeup") end
		for _, item in ipairs(M.filters.makeupItems) do item.Visible = M.emotes.kind == "Makeup" end
		for _, item in ipairs(M.filters.categoryItems) do item.Visible = accessories end
		for _, item in ipairs(M.filters.bodyItems) do item.Visible = body end
		M.filters.side.Visible = clothing
		M.filters.rest.Position = UDim2.fromOffset(0, accessories and 26 or clothing and -56 or M.emotes.kind == "Makeup" and 36 or 0)
		M.filters.box.Size = UDim2.fromOffset(clothing and 680 or 380, accessories and 470 or clothing and 388 or M.emotes.kind == "Makeup" and 480 or 444)
		M.filters.box.Position = UDim2.fromScale(0.5, (accessories or clothing or M.emotes.kind == "Makeup") and 0.5 or 0.47)
		M.filters.shade.Visible = true
	end
	M.tween(M.filters.shade, 0.2, {BackgroundTransparency = state and 0.5 or 1})
	M.tween(M.filters.scale, 0.3, {Scale = state and 1 or 0.85}, state and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
	if not state then M.filters.shade.Visible = false end
end

M.filters.choice("Reset", UDim2.new(0, 16, 0, 396), UDim2.new(0.35, -16, 0, 34), function() return false end, function()
	M.filters.draft = M.filters.default()
	if M.filters.owner ~= "studio" then M.filters.fix(M.emotes.kind, M.filters.draft) end
end)
M.filters.choice("Apply", UDim2.new(0.35, 8, 0, 396), UDim2.new(0.65, -24, 0, 34), function() return true end, function()
	M.filters.draft.creator = string.gsub(M.filters.creator.Text, "^%s*(.-)%s*$", "%1")
	if M.filters.owner == "studio" then
		M.studio.applied = table.clone(M.filters.draft)
		M.filters.set(false)
		M.studio.load(true)
		return
	end
	M.filters.applied = table.clone(M.filters.draft)
	M.filters.set(false)
	M.emotes.clearPreview()
	M.emotes.panel.Visible = false
	M.emotes.grid.Size = UDim2.new(1, 0, 1, -78)
	M.title.Text = (M.emotes.kind == "Emotes" and M.filters.applied.packs) and "Animation Packs" or M.emotes.kind
	M.emotes.query = M.search.Text
	M.placeholder.Visible = false
	M.emotes.page(true)
end)

M.connect(M.filters.open.Activated, function() M.filters.set(true) end)
M.connect(M.filters.shade.Activated, function() M.filters.set(false) end)
M.connect(M.minButton.Activated, function() M.filters.set(false) end)

M.AssetService = game:GetService("AssetService")
M.packs = {cache = {}, originals = {}, order = {"idle", "walk", "run", "jump", "fall", "climb", "swim"}}

function M.packs.data(id)
	if M.packs.cache[id] then return M.packs.cache[id] end
	local data = {}
	pcall(function()
		for _, entry in ipairs(M.AssetService:GetBundleDetailsAsync(id).Items) do
			if entry.Type == "Asset" then
				pcall(function()
					for _, object in ipairs(game:GetObjects("rbxassetid://" .. entry.Id)) do
						local list = object:GetDescendants()
						table.insert(list, object)
						for _, animation in ipairs(list) do
							if animation:IsA("Animation") and animation.Parent then
								local folder = animation.Parent.Name
								data[folder] = data[folder] or {}
								data[folder][animation.Name] = animation.AnimationId
							end
						end
						object:Destroy()
					end
				end)
			end
		end
	end)
	if not next(data) then return nil end
	M.packs.cache[id] = data
	return data
end

function M.packs.restart(character)
	local animate = character:FindFirstChild("Animate")
	local animator = character:FindFirstChildWhichIsA("Animator", true)
	if not (animate and animator) then return end
	animate.Disabled = true
	for _, track in ipairs(animator:GetPlayingAnimationTracks()) do track:Stop(0) end
	task.wait()
	animate.Disabled = false
end

function M.packs.apply(data, only)
	local character = M.player.Character
	local animate = character and character:FindFirstChild("Animate")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (animate and humanoid) or humanoid.RigType ~= Enum.HumanoidRigType.R15 then return false end
	local count = 0
	for folder, animations in pairs(data) do
		if only and not table.find(only, folder == "swimidle" and "swim" or folder) then continue end
		local target = animate:FindFirstChild(folder)
		local _, fallback = next(animations)
		for _, child in ipairs(target and target:GetChildren() or {}) do
			if child:IsA("Animation") then
				M.packs.originals[child] = M.packs.originals[child] or child.AnimationId
				child.AnimationId = animations[child.Name] or fallback
				count += 1
			end
		end
	end
	if count > 0 then
		local merged = table.clone(M.packs.equipped or {})
		for folder, animations in pairs(data) do
			if not only or table.find(only, folder == "swimidle" and "swim" or folder) then merged[folder] = animations end
		end
		M.packs.equipped = merged
		M.packs.restart(character)
	end
	return count > 0
end

function M.packs.reset()
	M.packs.equipped = nil
	if not next(M.packs.originals) then return end
	for animation, id in pairs(M.packs.originals) do animation.AnimationId = id end
	table.clear(M.packs.originals)
	if M.player.Character then M.packs.restart(M.player.Character) end
end

function M.packs.equip()
	local item = M.emotes.selected
	if not item then return end
	M.emotes.stop()
	M.emotes.info.Text = "Equipping..."
	local data = M.packs.data(item.Id)
	local ok = data and M.packs.apply(data, M.emotes.only)
	M.emotes.info.Text = ok and "Equipped" or "Can't equip in this game"
end

function M.packs.cycle(humanoid, data, token)
	local animator = humanoid:FindFirstChildOfClass("Animator")
	while token == M.emotes.previewToken and M.emotes.world do
		for _, folder in ipairs(M.packs.order) do
			if token ~= M.emotes.previewToken then return end
			local animations = (not M.emotes.only or table.find(M.emotes.only, folder)) and data[folder]
			if animations then
				local _, id = next(animations)
				local ok, track = pcall(M.emotes.load, animator, id)
				if ok then
					track.Looped = true
					if M.emotes.info.Text ~= "Equipped" then M.emotes.info.Text = "Preview: " .. folder end
				end
				task.wait(2.5)
				if ok then track:Stop(0.2) end
			end
		end
		task.wait(0.1)
	end
end

M.connect(M.player.CharacterAdded, function(character)
	table.clear(M.packs.originals)
	if not character:WaitForChild("Animate", 10) then return end
	task.wait(0.5)
	if M.packs.equipped and character == M.player.Character then M.packs.apply(M.packs.equipped) end
end)

M.gui.Destroying:Connect(function() task.spawn(M.packs.reset) end)

M.accessories = {cache = {}, worn = {}}

function M.accessories.typesFor(category)
	local list = {}
	for _, entry in ipairs(M.filters.categories) do
		if entry[2] and (category == "All" or category == entry[1]) then
			local ok, value = pcall(function() return Enum.AvatarAssetType[entry[2]] end)
			if ok and value then table.insert(list, value) end
		end
	end
	return list
end

function M.accessories.wanted(object)
	return object:IsA("Accessory") or object:IsA("Tool") or object:IsA("Clothing") or object:IsA("ShirtGraphic")
end

function M.accessories.template(id)
	local cached = M.accessories.cache[id]
	if cached then return cached end
	local ok, result = pcall(function()
		for _, object in ipairs(game:GetObjects("rbxassetid://" .. id)) do
			if M.accessories.wanted(object) then return object end
			for _, descendant in ipairs(object:GetDescendants()) do
				if M.accessories.wanted(descendant) then return descendant end
			end
		end
	end)
	result = ok and result or nil
	if result then M.accessories.cache[id] = result end
	return result
end

function M.accessories.make(template)
	local piece = template:Clone()
	for _, object in ipairs(piece:GetDescendants()) do
		if object:IsA("LuaSourceContainer") then object:Destroy() end
	end
	return piece
end

function M.accessories.attach(character, piece)
	local handle = piece:FindFirstChild("Handle")
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not (handle and handle:IsA("BasePart") and humanoid) then return false end
	handle.Massless, handle.CanCollide, handle.CanTouch, handle.CanQuery = true, false, false, false
	pcall(function() humanoid:AddAccessory(piece) end)
	local weld = handle:FindFirstChildWhichIsA("Weld")
	if piece.Parent == character and weld and weld.Part0 and weld.Part1 then return true end
	if weld then weld:Destroy() end
	local attachment = handle:FindFirstChildWhichIsA("Attachment")
	local part0, c0, c1
	if attachment then
		for _, object in ipairs(character:GetDescendants()) do
			if object:IsA("Attachment") and object.Name == attachment.Name and object.Parent.Parent == character and object.Parent:IsA("BasePart") then
				part0, c0, c1 = object.Parent, object.CFrame, attachment.CFrame
				break
			end
		end
	end
	if not part0 and piece:IsA("Accessory") then
		local names = M.clothing.parts[piece.AccessoryType.Name]
		for _, name in ipairs(names or {}) do
			local part = character:FindFirstChild(name)
			if part and part:IsA("BasePart") then
				part0, c0, c1 = part, CFrame.new(), CFrame.new()
				break
			end
		end
	end
	if not part0 then
		local head = character:FindFirstChild("Head")
		if not head then return false end
		part0, c0, c1 = head, CFrame.new(0, head.Size.Y / 2, 0), piece.AttachmentPoint
	end
	M.create("Weld", {Name = "AccessoryWeld", Part0 = part0, Part1 = handle, C0 = c0, C1 = c1, Parent = handle})
	piece.Parent = character
	return true
end

function M.accessories.show(clone, piece)
	local handle = piece:FindFirstChild("Handle")
	if not (handle and handle:IsA("BasePart")) then return nil end
	if piece:IsA("Tool") then
		local hand = clone:FindFirstChild("RightHand") or clone:FindFirstChild("Right Arm")
		if not hand then return nil end
		local grip = hand:FindFirstChild("RightGripAttachment")
		local base = grip and grip.CFrame or CFrame.new(0, -1, 0) * CFrame.Angles(-math.pi / 2, 0, 0)
		local target = hand.CFrame * base * piece.Grip:Inverse()
		local origin = handle.CFrame
		for _, part in ipairs(piece:GetDescendants()) do
			if part:IsA("BasePart") then
				part.Anchored = true
				part.CFrame = target * origin:ToObjectSpace(part.CFrame)
			end
		end
		piece.Parent = clone
		return handle
	end
	if not M.accessories.attach(clone, piece) then return nil end
	local weld = handle:FindFirstChildWhichIsA("Weld")
	if not weld then return nil end
	handle.Anchored = false
	handle.CFrame = weld.Part0.CFrame * weld.C0 * weld.C1:Inverse()
	return handle
end

function M.accessories.remove()
	local item = M.emotes.selected
	local worn = item and M.accessories.worn[item.Id]
	if worn then worn:Destroy() end
	if item then M.accessories.worn[item.Id] = nil end
	M.emotes.info.Text = "Removed"
end

function M.accessories.wear()
	local item = M.emotes.selected
	local character = M.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (item and humanoid) then M.emotes.info.Text = "Can't wear this item" return end
	M.emotes.info.Text = "Loading..."
	local template = M.accessories.template(item.Id)
	if M.emotes.selected ~= item then return end
	if not template then M.emotes.info.Text = "Can't load this item" return end
	if character ~= M.player.Character or not character.Parent then M.emotes.info.Text = "Can't wear this item" return end
	if M.accessories.worn[item.Id] then M.accessories.worn[item.Id]:Destroy() end
	local piece = M.accessories.make(template)
	piece:SetAttribute("MinervaId", item.Id)
	local ok = false
	if piece:IsA("Tool") then
		local backpack = M.player:FindFirstChildOfClass("Backpack")
		if backpack then
			piece.Parent = backpack
			pcall(function() humanoid:EquipTool(piece) end)
			ok = true
		end
	else
		ok = M.accessories.attach(character, piece)
	end
	if ok then M.accessories.worn[item.Id] = piece else piece:Destroy() end
	M.emotes.info.Text = ok and "Worn (only you can see it)" or "Can't wear this item"
end

M.connect(M.player.CharacterAdded, function() table.clear(M.accessories.worn) end)

M.gui.Destroying:Connect(function()
	for _, accessory in pairs(M.accessories.worn) do accessory:Destroy() end
end)

function M.clothing.enums(names)
	local list = {}
	for _, name in ipairs(names) do
		local ok, value = pcall(function() return Enum.AvatarAssetType[name] end)
		if ok and value then table.insert(list, value) end
	end
	return list
end

function M.clothing.spec(category)
	for _, entry in ipairs(M.clothing.categories) do
		if entry[1] == category then return entry end
	end
	return M.clothing.categories[1]
end

function M.clothing.pieces(item)
	local ids = {}
	if item.ItemType == "Bundle" then
		pcall(function()
			for _, entry in ipairs(M.AssetService:GetBundleDetailsAsync(item.Id).Items) do
				if entry.Type == "Asset" then table.insert(ids, entry.Id) end
			end
		end)
	else
		ids[1] = item.Id
	end
	local list = {}
	for _, id in ipairs(ids) do
		local template = M.accessories.template(id)
		if template and not template:IsA("Tool") then table.insert(list, template) end
	end
	return list
end

function M.clothing.slot(piece)
	if piece:IsA("Accessory") then return "layered:" .. piece.AccessoryType.Name end
	return "classic:" .. piece.ClassName
end

function M.clothing.put(character, piece)
	local slot = M.clothing.slot(piece)
	local old = M.clothing.worn[slot]
	if old then
		old:Destroy()
		M.clothing.worn[slot] = nil
	end
	if piece:IsA("Accessory") then
		if not M.accessories.attach(character, piece) then return false end
	elseif piece:IsA("Clothing") or piece:IsA("ShirtGraphic") then
		local class = piece.ClassName
		if not M.clothing.hidden[class] then
			for _, child in ipairs(character:GetChildren()) do
				if child.ClassName == class and child:GetAttribute("MinervaId") == nil then
					M.clothing.hidden[class] = child
					child.Parent = nil
					break
				end
			end
		end
		piece.Parent = character
	else
		return false
	end
	M.clothing.worn[slot] = piece
	return true
end

function M.clothing.wear()
	local item = M.emotes.selected
	local character = M.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (item and humanoid) then M.emotes.info.Text = "Can't wear this item" return end
	M.emotes.info.Text = "Loading..."
	local templates = M.clothing.pieces(item)
	if M.emotes.selected ~= item then return end
	if #templates == 0 then M.emotes.info.Text = "Can't load this item" return end
	if character ~= M.player.Character or not character.Parent then M.emotes.info.Text = "Can't wear this item" return end
	local count = 0
	for _, template in ipairs(templates) do
		local piece = M.accessories.make(template)
		piece:SetAttribute("MinervaId", item.Id)
		if M.clothing.put(character, piece) then count += 1 else piece:Destroy() end
	end
	M.emotes.info.Text = count > 0 and "Worn (only you can see it)" or "Can't wear this item"
end

function M.clothing.remove()
	local item = M.emotes.selected
	if not item then return end
	local character = M.player.Character
	for slot, piece in pairs(M.clothing.worn) do
		if piece:GetAttribute("MinervaId") == item.Id then
			piece:Destroy()
			M.clothing.worn[slot] = nil
			local class = string.match(slot, "^classic:(.+)")
			local original = class and M.clothing.hidden[class]
			if original and character then
				original.Parent = character
				M.clothing.hidden[class] = nil
			end
		end
	end
	M.emotes.info.Text = "Removed"
end

M.connect(M.player.CharacterAdded, function()
	table.clear(M.clothing.worn)
	table.clear(M.clothing.hidden)
end)

M.gui.Destroying:Connect(function()
	for _, piece in pairs(M.clothing.worn) do piece:Destroy() end
	local character = M.player.Character
	for _, original in pairs(M.clothing.hidden) do
		if character then original.Parent = character end
	end
end)

function M.makeup.spec(category)
	for _, entry in ipairs(M.makeup.categories) do
		if entry[1] == category then return entry end
	end
	return M.makeup.categories[2]
end

function M.makeup.template(id)
	if M.makeup.cache[id] then return M.makeup.cache[id] end
	pcall(function()
		for _, object in ipairs(game:GetObjects("rbxassetid://" .. id)) do
			local list = object:GetDescendants()
			table.insert(list, 1, object)
			for _, found in ipairs(list) do
				if found:IsA("Accessory") or found:IsA("Decal") then
					M.makeup.cache[id] = found
					return
				end
			end
		end
	end)
	return M.makeup.cache[id]
end

function M.makeup.pieces(item)
	local ids = {item.Id}
	if item.ItemType == "Bundle" then
		ids = {}
		pcall(function()
			for _, entry in ipairs(M.AssetService:GetBundleDetailsAsync(item.Id).Items) do
				if entry.Type == "Asset" then table.insert(ids, entry.Id) end
			end
		end)
	end
	local list = {}
	for _, id in ipairs(ids) do
		local template = M.makeup.template(id)
		if template then table.insert(list, template) end
	end
	return list
end

function M.makeup.existing(object)
	if object:IsA("Decal") then return object:FindFirstChildWhichIsA("WrapTextureTransfer") ~= nil end
	return object:IsA("Accessory") and (object.AccessoryType.Name == "Eyebrow" or object.AccessoryType.Name == "Eyelash")
end

function M.makeup.wear()
	local item = M.emotes.selected
	local character = M.player.Character
	local head = character and character:FindFirstChild("Head")
	if not (item and head and head:IsA("MeshPart")) then M.emotes.info.Text = "Makeup needs an R15 mesh head" return end
	M.emotes.info.Text = "Loading..."
	local templates = M.makeup.pieces(item)
	if M.emotes.selected ~= item or character ~= M.player.Character then return end
	M.makeup.drop(item.Id)
	local added = {}
	for _, template in ipairs(templates) do
		local piece = M.accessories.make(template)
		piece:SetAttribute("MinervaId", item.Id)
		if piece:IsA("Decal") then
			M.makeup.order += 1
			piece.ZIndex = M.makeup.order
			piece.Parent = head
			table.insert(added, piece)
		else
			local kind = piece.AccessoryType
			for _, other in ipairs(character:GetChildren()) do
				if other:IsA("Accessory") and other.AccessoryType == kind then
					if other:GetAttribute("MinervaId") == nil then
						M.makeup.hidden[other] = kind
						other.Parent = nil
					else
						other:Destroy()
					end
				end
			end
			if M.accessories.attach(character, piece) then table.insert(added, piece) else piece:Destroy() end
		end
	end
	M.makeup.worn[item.Id] = added
	M.emotes.info.Text = #added > 0 and "Worn (only you can see it)" or "Can't load this item"
end

function M.makeup.drop(id)
	for _, piece in ipairs(M.makeup.worn[id] or {}) do piece:Destroy() end
	M.makeup.worn[id] = nil
	local character = M.player.Character
	if not character then return end
	for original, kind in pairs(M.makeup.hidden) do
		local taken = false
		for _, other in ipairs(character:GetChildren()) do
			if other:IsA("Accessory") and other.AccessoryType == kind then taken = true end
		end
		if not taken then
			original.Parent = character
			M.body.rewire(character, original)
			M.makeup.hidden[original] = nil
		end
	end
end

function M.makeup.remove()
	if not M.emotes.selected then return end
	M.makeup.drop(M.emotes.selected.Id)
	M.emotes.info.Text = "Removed"
end

M.connect(M.player.CharacterAdded, function()
	table.clear(M.makeup.worn)
	table.clear(M.makeup.hidden)
end)

M.gui.Destroying:Connect(function()
	for id in pairs(M.makeup.worn) do M.makeup.drop(id) end
end)

function M.body.spec(category)
	for _, entry in ipairs(M.body.categories) do
		if entry[1] == category then return entry end
	end
	return M.body.categories[1]
end

M.body.slots = {
	Head = {"Head"},
	Torso = {"UpperTorso", "LowerTorso"},
	LeftArm = {"LeftUpperArm", "LeftLowerArm", "LeftHand"},
	RightArm = {"RightUpperArm", "RightLowerArm", "RightHand"},
	LeftLeg = {"LeftUpperLeg", "LeftLowerLeg", "LeftFoot"},
	RightLeg = {"RightUpperLeg", "RightLowerLeg", "RightFoot"},
}
M.body.order = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}
M.body.fields = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", "Face"}
M.body.sync = {"Shirt", "Pants", "ShirtGraphic", "BodyColors"}
M.body.tree = {
	{"UpperTorso", "LowerTorso", "WaistRigAttachment"},
	{"Head", "UpperTorso", "NeckRigAttachment"},
	{"LeftUpperArm", "UpperTorso", "LeftShoulderRigAttachment"},
	{"LeftLowerArm", "LeftUpperArm", "LeftElbowRigAttachment"},
	{"LeftHand", "LeftLowerArm", "LeftWristRigAttachment"},
	{"RightUpperArm", "UpperTorso", "RightShoulderRigAttachment"},
	{"RightLowerArm", "RightUpperArm", "RightElbowRigAttachment"},
	{"RightHand", "RightLowerArm", "RightWristRigAttachment"},
	{"LeftUpperLeg", "LowerTorso", "LeftHipRigAttachment"},
	{"LeftLowerLeg", "LeftUpperLeg", "LeftKneeRigAttachment"},
	{"LeftFoot", "LeftLowerLeg", "LeftAnkleRigAttachment"},
	{"RightUpperLeg", "LowerTorso", "RightHipRigAttachment"},
	{"RightLowerLeg", "RightUpperLeg", "RightKneeRigAttachment"},
	{"RightFoot", "RightLowerLeg", "RightAnkleRigAttachment"},
}

function M.body.bundle(id)
	local cached = M.body.cache[id]
	if cached then return cached end
	local items
	pcall(function() items = M.AssetService:GetBundleDetailsAsync(id).Items end)
	if not items then
		for _, host in ipairs({"https://catalog.roproxy.com", "https://catalog.roblox.com"}) do
			pcall(function()
				local response = game:HttpGet(host .. "/v1/bundles/" .. id .. "/details")
				items = game:GetService("HttpService"):JSONDecode(response).items
			end)
			if items then break end
		end
	end
	if not items then return nil end
	local result = {assets = {}}
	for _, entry in ipairs(items) do
		local kind = entry.Type or entry.type
		local value = tonumber(entry.Id or entry.id)
		if value and kind == "UserOutfit" then
			result.outfit = result.outfit or value
		elseif value and kind == "Asset" then
			table.insert(result.assets, value)
		end
	end
	M.body.cache[id] = result
	return result
end

function M.body.outfit(bundle)
	if not (bundle and bundle.outfit) then return nil end
	local ok, outfit = pcall(M.Players.GetHumanoidDescriptionFromOutfitId, M.Players, bundle.outfit)
	return ok and outfit or nil
end

function M.body.description(character, item)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local description
	if humanoid then
		local ok, applied = pcall(humanoid.GetAppliedDescription, humanoid)
		if ok then description = applied end
	end
	if not description then
		local ok, fetched = pcall(M.Players.GetHumanoidDescriptionFromUserId, M.Players, M.player.UserId)
		if ok then description = fetched end
	end
	description = description or Instance.new("HumanoidDescription")
	local isBundle = item.ItemType == "Bundle"
	local bundle = isBundle and M.body.bundle(item.Id)
	local outfit = M.body.outfit(bundle)
	if item.sub == "Heads" then
		if outfit and outfit.Head ~= 0 then
			description.Head = outfit.Head
			if outfit.Face ~= 0 then description.Face = outfit.Face end
		elseif not isBundle then
			description.Head = item.Id
		elseif bundle and bundle.assets[1] then
			description.Head = bundle.assets[1]
		else
			return nil
		end
	elseif not isBundle then
		local info = M.id.info(item.Id)
		local field = info and M.id.parts[info.AssetTypeId]
		if not field then return nil end
		description[field] = item.Id
	else
		if not outfit then return nil end
		for _, field in ipairs(M.body.fields) do
			pcall(function() description[field] = outfit[field] end)
		end
	end
	return description
end

function M.body.model(character, item)
	local description = M.body.description(character, item)
	if not description then return nil end
	local ok, model = pcall(M.Players.CreateHumanoidModelFromDescription, M.Players, description, Enum.HumanoidRigType.R15)
	return ok and model or nil
end

function M.body.frames(character)
	local lower = character:FindFirstChild("LowerTorso")
	if not (lower and lower:IsA("BasePart")) then return nil end
	local frames = {LowerTorso = CFrame.identity}
	for _, link in ipairs(M.body.tree) do
		local parentFrame = frames[link[2]]
		local parent, child = character:FindFirstChild(link[2]), character:FindFirstChild(link[1])
		if parentFrame and parent and child then
			local a, b = parent:FindFirstChild(link[3]), child:FindFirstChild(link[3])
			if a and b and a:IsA("Attachment") and b:IsA("Attachment") then
				frames[link[1]] = parentFrame * a.CFrame * b.CFrame:Inverse()
			end
		end
	end
	return frames
end

function M.body.assemble(model)
	local frames = M.body.frames(model)
	if not frames then return end
	local lower = model:FindFirstChild("LowerTorso")
	local base = lower.CFrame
	for name, relative in pairs(frames) do
		local part = model:FindFirstChild(name)
		if part and part ~= lower then part.CFrame = base * relative end
	end
	local root = model:FindFirstChild("HumanoidRootPart")
	local a, b = root and root:FindFirstChild("RootRigAttachment"), lower:FindFirstChild("RootRigAttachment")
	if a and b then root.CFrame = base * b.CFrame * a.CFrame:Inverse() end
	for _, object in ipairs(model:GetDescendants()) do
		if object.Name == "AccessoryWeld" and object:IsA("Weld") and object.Part0 and object.Part1 then
			local part0, part1 = object.Part0, object.Part1
			if part0:FindFirstAncestorWhichIsA("Accoutrement") then
				part0.CFrame = part1.CFrame * object.C1 * object.C0:Inverse()
			else
				part1.CFrame = part0.CFrame * object.C0 * object.C1:Inverse()
			end
		end
	end
	if root then
		for _, child in ipairs(model:GetChildren()) do
			local handle = child:IsA("Accoutrement") and child:FindFirstChild("Handle")
			if handle and (handle.Position - root.Position).Magnitude > 25 then child:Destroy() end
		end
	end
end

function M.body.preview(item, current)
	local character = M.player.Character
	if not character then return end
	local model = M.body.model(character, item)
	if current ~= M.emotes.previewToken then
		if model then model:Destroy() end
		return
	end
	if not model then M.emotes.info.Text = "Preview unavailable" return end
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		pcall(function()
			humanoid.AutomaticScalingEnabled = false
			humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		end)
		for _, child in ipairs(humanoid:GetChildren()) do
			if child:IsA("NumberValue") then child:Destroy() end
		end
	end
	for _, object in ipairs(model:GetDescendants()) do
		if object:IsA("BasePart") then
			object.Anchored, object.CanCollide, object.CanQuery, object.CanTouch = true, false, false, false
		elseif object:IsA("Motor6D") or object:IsA("Animator") or object:IsA("LuaSourceContainer") then
			object:Destroy()
		end
	end
	M.body.assemble(model)
	model:PivotTo(CFrame.new())
	M.emotes.world = M.create("WorldModel", {Parent = M.emotes.view}, {model})
	local orbit = M.emotes.orbit
	local head = item.sub == "Heads" and model:FindFirstChild("Head")
	if head then
		orbit.focus, orbit.distance, orbit.height = head.Position, 5, 0.3
	else
		local box, size = model:GetBoundingBox()
		orbit.focus, orbit.distance, orbit.height = box.Position, math.max(7, size.Y * 1.75), size.Y * 0.1
	end
	M.emotes.updateCamera()
	M.emotes.info.Text = "by " .. (item.CreatorName or "Unknown")
end

function M.body.release(name)
	local piece = M.body.pieces[name]
	if not piece then return end
	M.body.pieces[name] = nil
	piece.skin:Destroy()
	for _, entry in ipairs(piece.veiled) do
		if entry[1].Parent then entry[1].Transparency = entry[2] end
	end
end

function M.body.attachment(character, name, attach)
	local piece = M.body.pieces[name]
	if piece then return piece.atts[attach] end
	local part = character:FindFirstChild(name)
	local found = part and part:FindFirstChild(attach)
	return found and found:IsA("Attachment") and found.CFrame or nil
end

function M.body.resize(handle, factor)
	local function original(object, property)
		local value = object:GetAttribute("Minerva" .. property)
		if value == nil then
			value = object[property]
			object:SetAttribute("Minerva" .. property, value)
		end
		return value
	end
	if handle:FindFirstChildWhichIsA("WrapLayer") then return end
	handle.Size = original(handle, "Size") * factor
	for _, child in ipairs(handle:GetChildren()) do
		if child:IsA("SpecialMesh") then
			child.Scale = original(child, "Scale") * factor
			child.Offset = original(child, "Offset") * factor
		elseif child:IsA("Attachment") then
			local frame = original(child, "CFrame")
			child.CFrame = frame.Rotation + frame.Position * factor
		end
	end
end

function M.body.factor(new, old)
	return math.clamp((new.Size.X / old.Size.X + new.Size.Y / old.Size.Y) / 2, 0.6, 1.8)
end

function M.body.refit(character)
	for _, accessory in ipairs(character:GetChildren()) do
		local handle = accessory:IsA("Accoutrement") and accessory:FindFirstChild("Handle")
		local weld = handle and handle:FindFirstChildWhichIsA("Weld")
		local part = weld and weld.Part0
		if part and part.Parent == character then
			local piece = M.body.pieces[part.Name]
			for _, own in ipairs(handle:GetChildren()) do
				local base = own:IsA("Attachment") and part:FindFirstChild(own.Name)
				if base and base:IsA("Attachment") then
					local fitted = piece and piece.atts[own.Name]
					M.body.resize(handle, fitted and M.body.factor(piece.skin, part) or 1)
					weld.C0 = fitted and piece.weld.C0 * fitted or base.CFrame
					weld.C1 = own.CFrame
					break
				end
			end
		end
	end
end

function M.body.reflow(character)
	local old = M.body.frames(character)
	if not old then return end
	local relative = {LowerTorso = CFrame.identity}
	local lower = M.body.pieces.LowerTorso
	local oldRoot = character.LowerTorso:FindFirstChild("RootRigAttachment")
	if lower and lower.atts.RootRigAttachment and oldRoot then
		relative.LowerTorso = oldRoot.CFrame * lower.atts.RootRigAttachment:Inverse()
	end
	for _, link in ipairs(M.body.tree) do
		local parentFrame = relative[link[2]]
		local a, b = M.body.attachment(character, link[2], link[3]), M.body.attachment(character, link[1], link[3])
		if parentFrame and a and b then relative[link[1]] = parentFrame * a * b:Inverse() end
	end
	for name, piece in pairs(M.body.pieces) do
		local frame, base = relative[name], old[name]
		if frame and base then
			local offset = base:Inverse() * frame
			piece.weld.C0 = offset
			piece.skin.CFrame = piece.weld.Part0.CFrame * offset
		end
	end
	M.body.refit(character)
end

function M.body.dress(character, model)
	for _, class in ipairs(M.body.sync) do
		for _, child in ipairs(model:GetChildren()) do
			if child.ClassName == class then child:Destroy() end
		end
		local source = character:FindFirstChildOfClass(class)
		if source then
			local ok, copy = pcall(source.Clone, source)
			if ok and copy then copy.Parent = model end
		end
	end
end

function M.body.queueDress()
	if M.body.queued then return end
	M.body.queued = true
	task.defer(function()
		M.body.queued = false
		local character = M.player.Character
		if not character then return end
		for _, record in pairs(M.body.worn) do
			for _, model in ipairs(record.models) do
				if model.Parent == character then M.body.dress(character, model) end
			end
		end
	end)
end

function M.body.unhook()
	for _, connection in ipairs(M.body.hooks) do connection:Disconnect() end
	table.clear(M.body.hooks)
	M.body.hooked = nil
end

function M.body.hook(character)
	if M.body.hooked == character then return end
	M.body.unhook()
	M.body.hooked = character
	local function check(child)
		if table.find(M.body.sync, child.ClassName) then M.body.queueDress() end
		if child:IsA("Accoutrement") then task.defer(M.body.refit, character) end
	end
	table.insert(M.body.hooks, character.ChildAdded:Connect(check))
	table.insert(M.body.hooks, character.ChildRemoved:Connect(check))
end

function M.body.drop(id)
	local record = M.body.worn[id]
	if not record then return end
	M.body.worn[id] = nil
	for name, piece in pairs(M.body.pieces) do
		if piece.owner == id then M.body.release(name) end
	end
	for _, model in ipairs(record.models) do model:Destroy() end
	if M.player.Character then M.body.refit(M.player.Character) end
end

function M.body.prune()
	for id, record in pairs(M.body.worn) do
		for slot in pairs(record.slots) do
			local held = false
			for _, name in ipairs(M.body.slots[slot]) do
				local piece = M.body.pieces[name]
				if piece and piece.owner == id then held = true end
			end
			if not held then record.slots[slot] = nil end
		end
		if not next(record.slots) then M.body.drop(id) end
	end
end

function M.body.apply(item, only)
	local id = item.Id
	if M.body.loading[id] then return false, "Loading..." end
	local character = M.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return false, "Can't wear this item" end
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then return false, "Needs an R15 character" end
	local record = M.body.worn[id]
	local fresh = {}
	for _, slot in ipairs(item.sub == "Heads" and {"Head"} or item.field and {item.field} or only or M.body.order) do
		if not (record and record.slots[slot]) then table.insert(fresh, slot) end
	end
	if #fresh == 0 then return true end

	M.body.loading[id] = true
	local model = M.body.model(character, item)
	M.body.loading[id] = nil
	if not model then return false, "Can't load this item" end
	if character ~= M.player.Character or not character.Parent or not M.gui.Parent then
		model:Destroy()
		return false, "Can't apply this item"
	end

	for _, object in ipairs(model:GetDescendants()) do
		if object:IsA("JointInstance") or object:IsA("LuaSourceContainer") or object:IsA("FaceControls") then object:Destroy() end
	end

	record = M.body.worn[id] or {item = item, slots = {}, models = {}}
	local kept, got = {}, {}
	for _, slot in ipairs(fresh) do
		for _, name in ipairs(M.body.slots[slot]) do
			local skin, old = model:FindFirstChild(name), character:FindFirstChild(name)
			if skin and skin:IsA("BasePart") and old and old:IsA("BasePart") then
				M.body.release(name)
				local atts = {}
				for _, object in ipairs(skin:GetChildren()) do
					if object:IsA("Attachment") then atts[object.Name] = object.CFrame end
				end
				for _, object in ipairs(skin:GetDescendants()) do
					if object:IsA("Attachment") then object:Destroy() end
				end
				skin.Anchored, skin.CanCollide, skin.CanQuery, skin.CanTouch, skin.Massless = false, false, false, false, true
				skin.CFrame = old.CFrame
				local weld = Instance.new("Weld")
				weld.Name = "SkinWeld"
				weld.Part0, weld.Part1 = old, skin
				weld.Parent = skin
				local veiled = {{old, old.Transparency}}
				old.Transparency = 1
				for _, child in ipairs(old:GetChildren()) do
					if child:IsA("Decal") or child:IsA("Texture") then
						table.insert(veiled, {child, child.Transparency})
						child.Transparency = 1
					end
				end
				M.body.pieces[name] = {skin = skin, weld = weld, owner = id, atts = atts, veiled = veiled}
				kept[skin] = true
				got[slot] = true
			end
		end
	end
	if not next(got) then
		model:Destroy()
		return false, "Can't apply this item"
	end

	local modelHumanoid = model:FindFirstChildOfClass("Humanoid")
	for _, child in ipairs(model:GetChildren()) do
		if child ~= modelHumanoid and not kept[child] then child:Destroy() end
	end
	if modelHumanoid then
		for _, child in ipairs(modelHumanoid:GetChildren()) do child:Destroy() end
		for property, value in pairs({
			EvaluateStateMachine = false, BreakJointsOnDeath = false, RequiresNeck = false,
			DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None,
			HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff,
		}) do
			pcall(function() modelHumanoid[property] = value end)
		end
	end
	model.Name = "MinervaBody"
	M.body.dress(character, model)
	model.Parent = character
	for slot in pairs(got) do record.slots[slot] = true end
	table.insert(record.models, model)
	M.body.worn[id] = record
	M.body.hook(character)
	M.body.reflow(character)
	M.body.prune()
	return true
end

function M.body.rewire(character, accessory)
	local handle = accessory:FindFirstChild("Handle")
	local weld = handle and handle:FindFirstChildWhichIsA("Weld")
	if not (weld and weld.Part0) or weld.Part0:IsDescendantOf(character) then return end
	local target = character:FindFirstChild(weld.Part0.Name)
	if not (target and target:IsA("BasePart")) then return end
	for _, a in ipairs(handle:GetChildren()) do
		local at = a:IsA("Attachment") and target:FindFirstChild(a.Name)
		if at then
			weld.C0, weld.C1 = at.CFrame, a.CFrame
			break
		end
	end
	weld.Part0 = target
end

function M.body.wearHair(character, item)
	local template = M.accessories.template(item.Id)
	if M.emotes.selected ~= item then return nil end
	if not template or not template:IsA("Accessory") then return false end
	local piece = M.accessories.make(template)
	piece:SetAttribute("MinervaId", item.Id)
	if M.body.hair then
		M.body.hair:Destroy()
		M.body.hair = nil
	end
	if not M.accessories.attach(character, piece) then
		piece:Destroy()
		return false
	end
	M.body.hair = piece
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Accessory") and child ~= piece and child.AccessoryType == Enum.AccessoryType.Hair and child:GetAttribute("MinervaId") == nil then
			M.body.hidden[child] = true
			child.Parent = nil
		end
	end
	return true
end

function M.body.restoreHair(character)
	if M.body.hair then
		M.body.hair:Destroy()
		M.body.hair = nil
	end
	for accessory in pairs(M.body.hidden) do
		accessory.Parent = character
		M.body.rewire(character, accessory)
		M.body.hidden[accessory] = nil
	end
end

function M.body.wear()
	local item = M.emotes.selected
	local character = M.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not (item and humanoid) then M.emotes.info.Text = "Can't wear this item" return end
	M.emotes.info.Text = "Loading..."
	if item.sub == "Hair" then
		local ok = M.body.wearHair(character, item)
		if ok == nil then return end
		M.emotes.info.Text = ok and "Worn (only you can see it)" or "Can't wear this item"
		return
	end
	local ok, message = M.body.apply(item, M.emotes.only)
	if M.emotes.selected ~= item then return end
	M.emotes.info.Text = ok and "Applied (only you can see it)" or message
end

function M.body.remove()
	local item = M.emotes.selected
	local character = M.player.Character
	if not (item and character) then return end
	if item.sub == "Hair" then
		M.body.restoreHair(character)
	else
		M.body.drop(item.Id)
		M.body.reflow(character)
	end
	M.emotes.info.Text = "Removed"
end

M.connect(M.player.CharacterAdded, function(character)
	local pending = M.body.pending
	for _, record in pairs(M.body.worn) do
		local slots = {}
		for _, slot in ipairs(M.body.order) do
			if record.slots[slot] then table.insert(slots, slot) end
		end
		table.insert(pending, {item = record.item, slots = slots})
	end
	table.clear(M.body.worn)
	table.clear(M.body.pieces)
	table.clear(M.body.hidden)
	M.body.unhook()
	M.body.hair = nil
	if #pending == 0 then return end
	if not (character:WaitForChild("Humanoid", 10) and character:WaitForChild("Head", 10)) then return end
	local deadline = os.clock() + 8
	while not M.player:HasAppearanceLoaded() and os.clock() < deadline do task.wait(0.1) end
	task.wait(0.5)
	if character ~= M.player.Character or not M.gui.Parent then return end
	M.body.pending = {}
	for _, saved in ipairs(pending) do
		for _ = 1, 3 do
			if character ~= M.player.Character or not M.gui.Parent then return end
			if M.body.apply(saved.item, saved.slots) then break end
			task.wait(1)
		end
	end
end)

M.gui.Destroying:Connect(function()
	M.body.unhook()
	for id in pairs(M.body.worn) do M.body.drop(id) end
	local character = M.player.Character
	if character then M.body.restoreHair(character) end
end)

M.studio = {items = {}, cards = {}, chips = {}, tabs = {}, tab = "Clothing", token = 0, search = 0, yaw = 0, zoom = 1}

function M.studio.box(class, props, color, radius, parent)
	props.BorderSizePixel = 0
	props.Parent = parent
	local object = M.create(class, props, radius and {M.corner(radius)} or nil)
	if color then M.paint(object, "BackgroundColor3", color) else object.BackgroundTransparency = 1 end
	return object
end

function M.studio.button(text, props, color, textColor, parent, callback)
	if not props.AnchorPoint and props.Position and props.Size then
		local p, z = props.Position, props.Size
		props.AnchorPoint = Vector2.new(0.5, 0.5)
		props.Position = UDim2.new(p.X.Scale + z.X.Scale / 2, p.X.Offset + z.X.Offset / 2, p.Y.Scale + z.Y.Scale / 2, p.Y.Offset + z.Y.Offset / 2)
	end
	props.Text, props.Font, props.TextSize, props.AutoButtonColor = text, Enum.Font.BuilderSansBold, 15, false
	local b = M.studio.box("TextButton", props, color, 9, parent)
	M.paint(b, "TextColor3", textColor)
	M.bounce(b)
	M.connect(b.Activated, callback)
	return b
end

function M.studio.row(x, y, w, h, parent, padding)
	local row = M.studio.box("ScrollingFrame", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 2}, nil, nil, parent)
	M.create("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, padding), SortOrder = Enum.SortOrder.LayoutOrder, Parent = row})
	return row
end

function M.studio.categories(tab)
	if tab == "Clothing" then return M.clothing.categories end
	if tab == "Body" then return M.body.categories end
	if tab == "Makeup" then return M.makeup.categories end
	if tab == "Accessories" then return M.filters.categories end
	if tab == "Favorite" or tab == "Recent" then return {{"All"}} end
	return {{"Emotes", "EmoteAnimation"}, {"Animation Packs", bundle = "Animations"}}
end

function M.studio.find(id)
	for i, entry in ipairs(M.studio.items) do
		if entry.item.Id == id then return i, entry end
	end
end

function M.studio.count(slot)
	local total = 0
	for _, entry in ipairs(M.studio.items) do
		for _, name in ipairs(entry.slots) do
			if name == slot then total += 1 end
		end
	end
	return total
end

function M.studio.base(items)
	local key = ""
	for _, entry in ipairs(items) do
		if entry.body then key ..= entry.item.Id .. table.concat(entry.slots) .. ";" end
	end
	M.studio.bases = M.studio.bases or {}
	if M.studio.bases[key] then return M.studio.bases[key] end
	local character = M.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local ok, description = pcall(function() return humanoid:GetAppliedDescription() end)
	if not ok then ok, description = pcall(M.Players.GetHumanoidDescriptionFromUserId, M.Players, M.player.UserId) end
	if not ok then return nil end
	description = description:Clone()
	for _, sub in ipairs({"Full bodies", "Heads"}) do
		for _, entry in ipairs(items) do
			if entry.body and entry.item.sub == sub then
				local other = M.body.description(character, entry.item)
				if other then
					local fields = sub == "Heads" and {"Head", "Face"} or table.clone(entry.item.parts or M.body.fields)
					if table.find(fields, "Head") and not table.find(fields, "Face") then table.insert(fields, "Face") end
					for _, field in ipairs(fields) do
						pcall(function() description[field] = other[field] end)
					end
				end
			end
		end
	end
	local made, model = pcall(M.Players.CreateHumanoidModelFromDescription, M.Players, description, Enum.HumanoidRigType.R15)
	if not made then return nil end
	for _, object in ipairs(model:GetDescendants()) do
		if object:IsA("Accoutrement") or object:IsA("Clothing") or object:IsA("ShirtGraphic") or object:IsA("LuaSourceContainer") or M.makeup.existing(object) then object:Destroy() end
	end
	M.studio.bases[key] = model
	return model
end

function M.studio.camera()
	if not M.studio.focus then return end
	local yaw, distance = M.studio.yaw, M.studio.distance * M.studio.zoom
	M.studio.lens.CFrame = CFrame.lookAt(M.studio.focus + Vector3.new(math.sin(yaw) * distance, 0.4, -math.cos(yaw) * distance), M.studio.focus)
end

function M.studio.dress(base, items, view)
	local model = base:Clone()
	local head, root = model:FindFirstChild("Head"), model:FindFirstChild("HumanoidRootPart")
	M.body.assemble(model)
	M.rig.fit(model, M.look.draft, {})
	M.body.assemble(model)
	root.Anchored = true
	model:PivotTo(CFrame.new())
	local world = M.create("WorldModel", {Parent = view}, {model})
	for _, entry in ipairs(items) do
		for _, template in ipairs(entry.pieces) do
			local piece = M.accessories.make(template)
			if piece:IsA("Accessory") then
				if M.accessories.attach(model, piece) then
					local weld = piece.Handle:FindFirstChildWhichIsA("Weld")
					if weld and weld.Part0 then
						local own = M.player.Character and M.player.Character:FindFirstChild(weld.Part0.Name)
						if own then
							M.body.resize(piece.Handle, M.body.factor(weld.Part0, M.rig.base[own] or own))
							local attachment = piece.Handle:FindFirstChildWhichIsA("Attachment")
							if attachment and weld.Part0:FindFirstChild(attachment.Name) then weld.C1 = attachment.CFrame end
						end
						piece.Handle.CFrame = weld.Part0.CFrame * weld.C0 * weld.C1:Inverse()
					end
				end
			elseif piece:IsA("Decal") then
				piece.Parent = head
			else
				piece.Parent = model
			end
		end
	end
	return world, model:FindFirstChildOfClass("Humanoid"), root
end

function M.studio.animate(humanoid, item, alive)
	if not item then return end
	task.spawn(function()
		local animator = humanoid:FindFirstChildOfClass("Animator") or M.create("Animator", {Parent = humanoid})
		if item.ItemType ~= "Bundle" then
			local animation = M.emotes.animation(item.Id)
			if animation and alive() then pcall(function() M.emotes.load(animator, animation).Looped = true end) end
			return
		end
		local data = M.packs.merged(item)
		while data and alive() do
			for _, folder in ipairs(M.packs.order) do
				if not alive() then return end
				if data[folder] then
					local _, id = next(data[folder])
					local ok, track = pcall(M.emotes.load, animator, id)
					if ok then track.Looped = true end
					task.wait(2.5)
					if ok then pcall(track.Stop, track, 0.2) end
				end
			end
			task.wait(0.1)
		end
	end)
end

function M.studio.render()
	M.studio.token += 1
	local token = M.studio.token
	M.studio.status.Text = "Loading..."
	task.spawn(function()
		local base = M.studio.base(M.studio.items)
		if token ~= M.studio.token or not M.gui.Parent then return end
		if not base then M.studio.status.Text = "Can't build avatar" return end
		if M.studio.world then M.studio.world:Destroy() end
		local world, humanoid, root = M.studio.dress(base, M.studio.items, M.studio.view)
		M.studio.world = world
		M.studio.focus, M.studio.distance = root.Position, 9.5
		M.studio.camera()
		M.studio.status.Text = "Drag to rotate, scroll to zoom"
		local animation
		for _, entry in ipairs(M.studio.items) do
			local item = entry.item
			if item.kind == "Emotes" then
				if item.ItemType ~= "Bundle" then
					animation = item
				else
					if not (animation and animation.packs) then animation = {ItemType = "Bundle", packs = {}} end
					table.insert(animation.packs, item)
				end
			end
		end
		M.studio.animate(humanoid, animation, function() return token == M.studio.token and world.Parent ~= nil end)
	end)
end

function M.studio.wearing()
	for _, child in ipairs(M.studio.worn:GetChildren()) do
		if child:IsA("GuiButton") then child:Destroy() end
	end
	for i, entry in ipairs(M.studio.items) do
		local b = M.create("ImageButton", {LayoutOrder = i, Size = UDim2.fromOffset(58, 58), BackgroundColor3 = M.theme.card, Image = M.studio.thumb(entry.item), Parent = M.studio.worn}, {M.corner(10)})
		M.create("TextLabel", {Position = UDim2.new(1, -17, 0, 1), Size = UDim2.fromOffset(16, 16), Text = "×", TextSize = 16, Font = Enum.Font.BuilderSansBold, BackgroundColor3 = M.theme.text, TextColor3 = M.theme.bg, Parent = b}, {M.corner(8)})
		b.Activated:Connect(function() M.studio.toggle(entry.item) end)
	end
	M.studio.counter.Text = "Wearing " .. #M.studio.items .. "   •   Head " .. M.studio.count("Hat") .. "/3"
	for id, line in pairs(M.studio.cards) do line.Transparency = M.studio.find(id) and 0 or 1 end
end

function M.studio.thumb(item)
	return "rbxthumb://type=" .. (item.ItemType == "Bundle" and "BundleThumbnail" or "Asset") .. "&id=" .. item.Id .. "&w=150&h=150"
end

function M.studio.read(item)
	local entry = {item = item, pieces = {}, slots = {}}
	local ok = pcall(function()
		if item.kind == "Emotes" then
			if item.ItemType == "Bundle" then
				entry.anim = true
				for _, name in ipairs(item.parts or M.packs.order) do table.insert(entry.slots, "Anim:" .. name) end
			else
				entry.slots = {"Emote"}
			end
		elseif item.kind == "Body" and item.sub ~= "Hair" then
			entry.body = true
			for _, name in ipairs(item.sub == "Heads" and {"Head"} or item.parts or M.body.order) do
				table.insert(entry.slots, "Part:" .. name)
			end
		else
			entry.pieces = (item.kind == "Makeup" and M.makeup or M.clothing).pieces(item)
			for _, piece in ipairs(entry.pieces) do
				table.insert(entry.slots, piece:IsA("Accessory") and piece.AccessoryType.Name or piece:IsA("Decal") and "Paint" or piece.ClassName)
			end
		end
	end)
	return entry, ok and #entry.slots > 0
end

function M.studio.add(item)
	if M.studio.busy then return false end
	M.studio.busy = true
	M.studio.status.Text = "Loading..."
	local entry, ok = M.studio.read(item)
	M.studio.busy = false
	if not ok then M.studio.status.Text = "Can't load this item" return false end
	local added = {}
	for _, slot in ipairs(entry.slots) do
		added[slot] = (added[slot] or 0) + 1
		local limit = slot == "Hat" and 3 or slot == "Paint" and 6
		if limit and M.studio.count(slot) + added[slot] > limit then
			M.studio.status.Text = slot == "Hat" and "Only 3 head accessories allowed" or "Only 6 makeup layers allowed"
			return false
		end
	end
		for i = #M.studio.items, 1, -1 do
			local old, keep = M.studio.items[i], {}
			for _, slot in ipairs(M.studio.items[i].slots) do
				if slot == "Hat" or slot == "Paint" or not added[slot] then table.insert(keep, slot) end
			end
			if #keep < #old.slots then
				if (old.body or old.anim) and #keep > 0 then
					old.slots, old.item = keep, table.clone(old.item)
					old.item.parts = {}
					for _, slot in ipairs(keep) do table.insert(old.item.parts, string.sub(slot, 6)) end
				else
					table.remove(M.studio.items, i)
				end
			end
		end
	table.insert(M.studio.items, entry)
	return true
end

function M.studio.toggle(item)
	local index = M.studio.find(item.Id)
	if index then
		table.remove(M.studio.items, index)
	else
		if not M.studio.add(item) then return end
		M.studio.remember("Recent", item)
	end
	M.studio.wearing()
	M.studio.render()
end

function M.studio.load(reset)
	if not reset and (M.studio.loading or not M.studio.pages or M.studio.pages.IsFinished) then return end
	if reset then
		M.studio.search += 1
		M.studio.pages = nil
		for _, child in ipairs(M.studio.grid:GetChildren()) do
			if child:IsA("GuiButton") then child:Destroy() end
		end
		table.clear(M.studio.cards)
		M.studio.grid.CanvasPosition = Vector2.zero
	end
	M.studio.loading = true
	local token, tab, entry, text, pages = M.studio.search, M.studio.tab, M.studio.category, M.studio.input.Text, M.studio.pages
	M.studio.empty.Text = "Loading..."
	M.studio.empty.Visible = reset
	task.spawn(function()
		local ok, items = pcall(function()
			local direct = reset and tab ~= "Favorite" and tab ~= "Recent" and entry[1] ~= "Looks" and M.id.lookup(text)
			if direct then
				pages = nil
				return direct
			end
			if not reset then
				pages:AdvanceToNextPageAsync()
			elseif tab == "Favorite" or tab == "Recent" then
				local found = {}
				for _, saved in ipairs(M.studio.library[tab]) do
					if text == "" or string.find(string.lower(saved.Name or ""), string.lower(text), 1, true) then table.insert(found, table.clone(saved)) end
				end
				return found
			elseif entry[1] == "Looks" then
				local id = M.assetId(text)
				if not id then return {} end
				return {{Id = id, ItemType = "Bundle", Name = M.AssetService:GetBundleDetailsAsync(id).Name}}
			else
				local params = CatalogSearchParams.new()
				if entry.bundle then
					params.BundleTypes = {Enum.BundleType[entry.bundle]}
				elseif tab == "Accessories" then
					params.AssetTypes = M.accessories.typesFor(entry[1])
				else
					params.AssetTypes = M.clothing.enums(entry.types or {entry[2]})
				end
				params.SearchKeyword = entry.keyword and (entry.keyword .. " " .. text) or text
				local applied = M.studio.applied
				params.SortType = Enum.CatalogSortType[applied.sort]
				if applied.creator ~= "" then params.CreatorName = applied.creator end
				if applied.min > 0 then params.MinPrice = applied.min end
				if applied.max ~= M.filters.limit then params.MaxPrice = applied.max end
				params.Limit = 30
				pages = M.AvatarEditorService:SearchCatalog(params)
			end
			return pages:GetCurrentPage()
		end)
		if token ~= M.studio.search or not M.gui.Parent then return end
		M.studio.loading, M.studio.pages = false, pages
		for _, item in ipairs(ok and items or {}) do
			if not item.kind then item.kind, item.sub = tab, tab == "Body" and entry[1] or nil end
			local card = M.create("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = M.theme.card, Parent = M.studio.grid}, {M.corner(10)})
			M.studio.cards[item.Id] = M.create("UIStroke", {Color = M.theme.text, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = M.studio.find(item.Id) and 0 or 1, Parent = card})
			M.create("ImageLabel", {Position = UDim2.fromOffset(9, 5), Size = UDim2.fromOffset(92, 92), BackgroundTransparency = 1, Image = M.studio.thumb(item), Parent = card})
			M.create("TextLabel", {Position = UDim2.fromOffset(6, 99), Size = UDim2.new(1, -12, 0, 32), BackgroundTransparency = 1, Text = item.Name, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.BuilderSansBold, TextSize = 13, TextColor3 = M.theme.text, Parent = card})
			M.bounce(card)
			card.Activated:Connect(function()
				if M.v11.kind(item) then M.studio.picker(item) else M.studio.toggle(item) end
			end)
			local star = M.create("TextButton", {Position = UDim2.new(1, -28, 0, 4), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = M.theme.bg, Text = M.studio.listed("Favorite", item.Id) and "★" or "☆", TextSize = 18, Font = Enum.Font.BuilderSansBold, TextColor3 = M.theme.text, AutoButtonColor = false, Parent = card}, {M.corner(12)})
			star.Activated:Connect(function() star.Text = M.studio.favorite(item) and "★" or "☆" end)
		end
		M.studio.empty.Text = not ok and "Catalog is unavailable" or tab == "Favorite" and "Press ☆ on an item to add it here" or tab == "Recent" and "Items you wear will appear here" or entry[1] == "Looks" and "Paste a Look link or ID into Search" or "Nothing found"
		M.studio.empty.Visible = next(M.studio.cards) == nil
	end)
end

function M.studio.pick(entry)
	M.studio.category = entry
	for name, chip in pairs(M.studio.chips) do
		chip.BackgroundTransparency = name == entry[1] and 0 or 1
		chip.TextColor3 = name == entry[1] and M.theme.text or M.theme.muted
	end
	M.studio.load(true)
end

function M.studio.select(tab)
	M.studio.tab = tab
	for name, parts in pairs(M.studio.tabs) do
		parts[1].TextColor3 = name == tab and M.theme.text or M.theme.muted
		M.tween(parts[2], 0.25, {Size = UDim2.new(name == tab and 1 or 0, 0, 0, 2)})
	end
	for _, chip in pairs(M.studio.chips) do chip:Destroy() end
	table.clear(M.studio.chips)
	local list = M.studio.categories(tab)
	for i, entry in ipairs(list) do
		if entry[1] ~= "Gear" then
			local chip = M.create("TextButton", {LayoutOrder = i, AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 28), Text = entry[1], Font = Enum.Font.BuilderSansBold, TextSize = 14, AutoButtonColor = false, BackgroundColor3 = M.theme.card, Parent = M.studio.sub}, {M.corner(8), M.create("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)})})
			M.studio.chips[entry[1]] = chip
			chip.Activated:Connect(function() M.studio.pick(entry) end)
		end
	end
	M.studio.sub.CanvasPosition = Vector2.zero
	M.studio.pick(list[tab == "Makeup" and 2 or 1])
end

function M.studio.open(state)
	if not state then
		M.outfits.editing = nil
		M.filters.set(false)
	end
	if state then
		M.profile.set(false)
		M.filters.set(false)
		M.studio.scale.Scale = M.fit() * 0.9
		M.tween(M.studio.scale, 0.3, {Scale = M.fit()}, Enum.EasingStyle.Back)
	end
	M.studio.frame.Visible = state
	M.window.Visible = not state
	if state then
		M.studio.wearing()
		M.studio.select(M.studio.tab)
		M.studio.render()
	end
end

M.studio.frame = M.studio.box("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(880, 540), Active = true, Visible = false}, "bg", 16, M.gui)
M.stroke(M.studio.frame, "line")
M.studio.scale = M.create("UIScale", {Parent = M.studio.frame})
M.paint(M.studio.box("ImageLabel", {Position = UDim2.fromOffset(16, 11), Size = UDim2.fromOffset(28, 28)}, nil, nil, M.studio.frame), "Image", "logo")
M.label({Text = "Avatar Studio", Font = Enum.Font.BuilderSansBold, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(54, 10), Size = UDim2.fromOffset(200, 30), Parent = M.studio.frame}, "text")
M.studio.button("Reset", {Position = UDim2.fromOffset(682, 10), Size = UDim2.fromOffset(84, 30)}, "card", "text", M.studio.frame, function()
	table.clear(M.studio.items)
	M.look.draft = M.look.default()
	M.settings.refresh()
	M.studio.wearing()
	M.studio.render()
end)
M.studio.button("Back", {Position = UDim2.fromOffset(778, 10), Size = UDim2.fromOffset(86, 30)}, "accent", "bg", M.studio.frame, function() M.studio.open(false) end)

M.studio.stage = M.studio.box("Frame", {Position = UDim2.fromOffset(16, 52), Size = UDim2.fromOffset(300, 368), Active = true}, "card", 14, M.studio.frame)
M.studio.view = M.studio.box("ViewportFrame", {Size = UDim2.fromScale(1, 1), Ambient = Color3.fromRGB(190, 190, 190), Active = true}, nil, nil, M.studio.stage)
M.studio.lens = M.create("Camera", {FieldOfView = 40, Parent = M.studio.view})
M.studio.view.CurrentCamera = M.studio.lens
M.studio.status = M.label({Text = "", TextSize = 13, Position = UDim2.new(0, 8, 1, -24), Size = UDim2.new(1, -16, 0, 18), Parent = M.studio.stage}, "muted")
M.studio.counter = M.label({Text = "", Font = Enum.Font.BuilderSansBold, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(18, 428), Size = UDim2.fromOffset(300, 20), Parent = M.studio.frame}, "text")
M.studio.worn = M.studio.row(16, 454, 300, 72, M.studio.frame, 8)

M.studio.bar = M.studio.row(332, 52, 532, 36, M.studio.frame, 6)
for i, name in ipairs({"Clothing", "Body", "Accessories", "Makeup", "Emotes", "Favorite", "Recent"}) do
	local tab = M.create("TextButton", {LayoutOrder = i, Size = UDim2.fromOffset(name == "Accessories" and 92 or 68, 34), BackgroundTransparency = 1, Text = name, Font = Enum.Font.BuilderSansBold, TextSize = 14, Parent = M.studio.bar})
	local line = M.studio.box("Frame", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.fromScale(0.5, 1), Size = UDim2.new(0, 0, 0, 2)}, "accent", nil, tab)
	M.studio.tabs[name] = {tab, line}
	M.connect(tab.Activated, function() M.studio.select(name) end)
end
M.studio.sub = M.studio.row(332, 96, 532, 34, M.studio.frame, 4)
M.studio.input = M.studio.box("TextBox", {Position = UDim2.fromOffset(332, 136), Size = UDim2.fromOffset(532, 30), Text = "", PlaceholderText = "Search", Font = Enum.Font.BuilderSans, TextSize = 15, ClearTextOnFocus = false, ClipsDescendants = true}, "card", 8, M.studio.frame)
M.paint(M.studio.input, "TextColor3", "text")
M.paint(M.studio.input, "PlaceholderColor3", "muted")
M.connect(M.studio.input.FocusLost, function(enter) if enter then M.studio.load(true) end end)
M.studio.grid = M.studio.box("ScrollingFrame", {Position = UDim2.fromOffset(332, 174), Size = UDim2.fromOffset(532, 352), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3}, nil, nil, M.studio.frame)
M.create("UIGridLayout", {CellSize = UDim2.fromOffset(110, 136), CellPadding = UDim2.fromOffset(8, 8), Parent = M.studio.grid})
M.create("UIPadding", {PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), Parent = M.studio.grid})
M.studio.empty = M.label({Text = "", TextSize = 15, Position = UDim2.fromOffset(332, 320), Size = UDim2.fromOffset(532, 24), Parent = M.studio.frame}, "muted")

M.connect(M.studio.grid:GetPropertyChangedSignal("CanvasPosition"), function()
	local grid = M.studio.grid
	if grid.CanvasPosition.Y + grid.AbsoluteWindowSize.Y >= grid.AbsoluteCanvasSize.Y - 60 then M.studio.load(false) end
end)
M.connect(M.studio.view.InputBegan, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then M.studio.drag = input.Position.X end
end)
M.connect(M.UserInputService.InputChanged, function(input)
	if not M.studio.frame.Visible then return end
	if M.studio.drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		M.studio.yaw -= (input.Position.X - M.studio.drag) * 0.012
		M.studio.drag = input.Position.X
		M.studio.camera()
	elseif input.UserInputType == Enum.UserInputType.MouseWheel and M.profile.inside(M.studio.stage, input.Position) then
		M.studio.zoom = math.clamp(M.studio.zoom - input.Position.Z * 0.1, 0.5, 1.3)
		M.studio.camera()
	end
end)
M.connect(M.UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then M.studio.drag = nil end
end)

M.studio.entry = M.studio.button("✦", {Position = UDim2.fromOffset(0, 278), Size = UDim2.new(1, 0, 0, 34), ClipsDescendants = true}, "accent", "bg", M.side, function() M.studio.open(true) end)
M.studio.entry.Text = "✦  Avatar Studio"

M.outfits = {list = {}, file = "Minerva_outfits.json", tags = {Clothing = "C", Accessories = "A", Makeup = "M", Emotes = "E", Hair = "R", Heads = "H", ["Full bodies"] = "F"}}
M.HttpService = game:GetService("HttpService")
M.outfits.token, M.outfits.pieces, M.outfits.bodies, M.outfits.hidden = 0, {}, {}, {}

M.connect(M.player.CharacterAdded, function(character)
	local saved = M.outfits.active
	local bodies = M.body.pending
	for i = #bodies, 1, -1 do
		if table.find(M.outfits.bodies, bodies[i].item.Id) then table.remove(bodies, i) end
	end
	table.clear(M.outfits.pieces)
	table.clear(M.outfits.bodies)
	table.clear(M.outfits.hidden)
	if not saved or not character:WaitForChild("Humanoid", 10) then return end
	local deadline = os.clock() + 8
	while not M.player:HasAppearanceLoaded() and os.clock() < deadline do task.wait(0.1) end
	task.wait(1)
	if character == M.player.Character and M.gui.Parent then M.outfits.apply(saved) end
end)

M.gui.Destroying:Connect(function() task.spawn(M.outfits.takeOff) end)

pcall(function()
	for _, saved in ipairs(M.HttpService:JSONDecode(readfile(M.outfits.file))) do
		if type(saved.name) == "string" and type(saved.code) == "string" then table.insert(M.outfits.list, saved) end
	end
end)

function M.outfits.store()
	return (pcall(function() writefile(M.outfits.file, M.HttpService:JSONEncode(M.outfits.list)) end))
end

function M.outfits.encode()
	local parts = {}
	for _, entry in ipairs(M.studio.items) do
		local item = entry.item
		local mask = ""
		local order = item.kind == "Emotes" and M.packs.order or M.body.order
		if item.parts and #item.parts < #order then
			mask = "_"
			for _, name in ipairs(item.parts) do mask ..= table.find(order, name) end
		end
		table.insert(parts, M.outfits.tags[item.sub or item.kind] .. item.Id .. (item.ItemType == "Bundle" and "b" or "") .. mask)
	end
	return "MNV1:" .. table.concat(parts, ".") .. M.look.encode(M.look.draft)
end

function M.outfits.decode(code)
	local body, look = string.match(code, "^%s*MNV1:([%w%._]*)([;%w,:]*)%s*$")
	if not body then return nil end
	local items = {}
	for tag, id, bundle, mask in string.gmatch(body, "(%u)(%d+)(b?)_?(%d*)") do
		for name, value in pairs(M.outfits.tags) do
			if value == tag and #items < 30 then
				local sub = (tag == "R" or tag == "H" or tag == "F") and name or nil
				table.insert(items, {Id = tonumber(id), kind = sub and "Body" or name, sub = sub, ItemType = bundle == "b" and "Bundle" or "Asset", Name = ""})
				for digit in string.gmatch(mask, "%d") do
					local item = items[#items]
					item.parts = item.parts or {}
					table.insert(item.parts, (tag == "E" and M.packs.order or M.body.order)[tonumber(digit)])
				end
			end
		end
	end
	return (#items > 0 or look ~= "") and items or nil
end

function M.outfits.add(name, code)
	table.insert(M.outfits.list, 1, {name = name, code = code})
	M.outfits.status.Text = M.outfits.store() and "Saved" or "Saved until you close the script (no file access)"
	if M.outfits.frame.Visible then M.outfits.draw() end
end

function M.outfits.takeOff()
	local character = M.player.Character
	for _, piece in ipairs(M.outfits.pieces) do piece:Destroy() end
	table.clear(M.outfits.pieces)
	for _, id in ipairs(M.outfits.bodies) do M.body.drop(id) end
	table.clear(M.outfits.bodies)
	for object, parent in pairs(M.outfits.hidden) do
		pcall(function()
			if character and (parent == character or parent:IsDescendantOf(character)) then
				object.Parent = parent
				if object:IsA("Accessory") then M.body.rewire(character, object) end
			end
		end)
	end
	table.clear(M.outfits.hidden)
	if M.outfits.pack then M.packs.reset() end
	M.emotes.stop()
	if character then M.body.reflow(character) end
	M.outfits.pack, M.outfits.active = false, nil
end

function M.outfits.apply(saved)
	local character = M.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local items = M.outfits.decode(saved.code)
	if M.outfits.busy or not (humanoid and items) then return end
	M.outfits.busy = true
	local ok = pcall(function()
		M.outfits.takeOff()
		for id in pairs(table.clone(M.body.worn)) do M.body.drop(id) end
		M.body.restoreHair(character)
		M.look.worn = M.look.parse(saved.code)
		local head = character:FindFirstChild("Head")
		local old = character:GetChildren()
		for _, child in ipairs(head and head:GetChildren() or {}) do
			if child:IsA("Decal") and M.makeup.existing(child) then table.insert(old, child) end
		end
		for _, object in ipairs(#items > 0 and old or {}) do
			if object:IsA("Accessory") or object:IsA("Clothing") or object:IsA("ShirtGraphic") or object:IsA("Decal") then
				M.outfits.hidden[object] = object.Parent
				object.Parent = nil
			end
		end
		local order = {["Full bodies"] = 1, Heads = 2}
		table.sort(items, function(a, b) return (order[a.sub] or 3) < (order[b.sub] or 3) end)
		local failed = 0
		for _, item in ipairs(items) do
			if character ~= M.player.Character then return end
			if order[item.sub] then
				if M.body.apply(item, item.parts) then table.insert(M.outfits.bodies, item.Id) else failed += 1 end
			elseif item.kind == "Emotes" then
				if item.ItemType == "Bundle" then
					local data = M.packs.data(item.Id)
					if data and M.packs.apply(data, item.parts) then M.outfits.pack = true else failed += 1 end
				else
					local animation = M.emotes.animation(item.Id)
					if animation then pcall(function() M.emotes.track = M.emotes.load(humanoid:FindFirstChildOfClass("Animator"), animation) end) end
				end
			else
				local entry, loaded = M.studio.read(item)
				if not loaded then failed += 1 end
				for _, template in ipairs(entry.pieces) do
					local piece = M.accessories.make(template)
					piece:SetAttribute("MinervaId", item.Id)
					if piece:IsA("Accessory") then
						M.accessories.attach(character, piece)
					elseif piece:IsA("Decal") then
						local skin = M.body.pieces.Head
						piece.Parent = skin and skin.skin or head
					else
						piece.Parent = character
					end
					table.insert(M.outfits.pieces, piece)
				end
			end
		end
		M.body.reflow(character)
		M.outfits.active = saved
		M.outfits.status.Text = failed == 0 and "Outfit on (only items are visible to you)" or failed .. " item(s) failed to load"
	end)
	M.outfits.busy = false
	if not ok then M.outfits.status.Text = "Can't apply this outfit" end
end

function M.outfits.edit(saved)
	local items = M.outfits.decode(saved.code)
	if not items or M.studio.busy then return end
	M.outfits.open(false)
	M.studio.open(true)
	M.outfits.editing = saved
	M.look.draft = M.look.parse(saved.code)
	table.clear(M.studio.items)
	task.spawn(function()
		local failed = 0
		for _, item in ipairs(items) do
			if not M.studio.add(item) then failed += 1 end
		end
		M.studio.wearing()
		M.studio.render()
		if failed > 0 then M.studio.counter.Text ..= "   •   " .. failed .. " failed" end
	end)
end

function M.outfits.clear()
	M.outfits.token += 1
	for _, child in ipairs(M.outfits.grid:GetChildren()) do
		if child:IsA("Frame") then child:Destroy() end
	end
end

function M.outfits.draw()
	M.outfits.clear()
	local token, queue = M.outfits.token, {}
	M.outfits.empty.Visible = #M.outfits.list == 0
	for i, saved in ipairs(M.outfits.list) do
		local card = M.create("Frame", {LayoutOrder = i, BackgroundColor3 = M.theme.card, Parent = M.outfits.grid}, {M.corner(14)})
		local name = M.create("TextBox", {Position = UDim2.fromOffset(12, 8), Size = UDim2.new(1, -24, 0, 24), BackgroundTransparency = 1, Text = saved.name, ClearTextOnFocus = false, ClipsDescendants = true, Font = Enum.Font.BuilderSansBold, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = M.theme.text, Parent = card})
		name.FocusLost:Connect(function()
			saved.name = name.Text ~= "" and string.sub(name.Text, 1, 30) or saved.name
			name.Text = saved.name
			M.outfits.store()
		end)
		local view = M.create("ViewportFrame", {Position = UDim2.fromOffset(10, 38), Size = UDim2.new(1, -20, 0, 214), BackgroundColor3 = M.theme.bg, Ambient = Color3.fromRGB(190, 190, 190), Parent = card}, {M.corner(10)})
		local loading = M.create("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "Loading...", Font = Enum.Font.BuilderSans, TextSize = 14, TextColor3 = M.theme.muted, Parent = view})
		table.insert(queue, {saved = saved, view = view, loading = loading})
		local function action(text, x, w, main, callback)
			local b = M.create("TextButton", {Position = UDim2.fromOffset(x, 262), Size = UDim2.fromOffset(w, 30), Text = text, Font = Enum.Font.BuilderSansBold, TextSize = 14, AutoButtonColor = false, BackgroundColor3 = main and M.theme.accent or M.theme.line, TextColor3 = main and M.theme.bg or M.theme.text, Parent = card}, {M.corner(8)})
			M.bounce(b)
			b.Activated:Connect(function() callback(b) end)
		end
		action(M.outfits.active == saved and "Take off" or "Wear", 10, 76, true, function(b)
			if M.outfits.busy then return end
			local off = M.outfits.active == saved
			b.Text = "..."
			task.spawn(function()
				if off then M.outfits.takeOff() else M.outfits.apply(saved) end
				if M.outfits.frame.Visible then M.outfits.draw() end
			end)
		end)
		action("Edit", 92, 50, false, function() M.outfits.edit(saved) end)
		action("Copy", 148, 54, false, function()
			local copy = setclipboard or toclipboard
			local ok = copy and pcall(copy, saved.code)
			if not ok then M.outfits.input.Text = saved.code end
			M.outfits.status.Text = ok and "Code copied, send it to a friend" or "Copy the code from the field above"
		end)
		action("Delete", 208, 52, false, function(b)
			if b.Text ~= "Sure?" then b.Text = "Sure?" return end
			if M.outfits.active == saved then M.outfits.takeOff() end
			table.remove(M.outfits.list, table.find(M.outfits.list, saved))
			M.outfits.store()
			M.outfits.draw()
		end)
	end
	task.spawn(function()
		for _, job in ipairs(queue) do
			if token ~= M.outfits.token then return end
			local items, animation = {}, nil
			for _, item in ipairs(M.outfits.decode(job.saved.code) or {}) do
				local entry, ok = M.studio.read(item)
				if ok then table.insert(items, entry) end
				if item.kind == "Emotes" and (item.ItemType == "Bundle" or not animation) then animation = item end
			end
			local base = M.studio.base(items)
			if token ~= M.outfits.token then return end
			if base then
				local world, humanoid, root = M.studio.dress(base, items, job.view)
				local lens = M.create("Camera", {FieldOfView = 40, CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 0.3, -9.5), root.Position), Parent = job.view})
				job.view.CurrentCamera = lens
				job.loading:Destroy()
				M.studio.animate(humanoid, animation, function() return token == M.outfits.token and world.Parent ~= nil end)
			else
				job.loading.Text = "Preview unavailable"
			end
		end
	end)
end

function M.outfits.open(state)
	if state then
		M.profile.set(false)
		M.filters.set(false)
		M.outfits.status.Text = ""
		M.outfits.scale.Scale = M.fit() * 0.9
		M.tween(M.outfits.scale, 0.3, {Scale = M.fit()}, Enum.EasingStyle.Back)
	end
	M.outfits.frame.Visible = state
	M.window.Visible = not state
	if state then M.outfits.draw() else M.outfits.clear() end
end

M.outfits.frame = M.studio.box("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(880, 540), Active = true, Visible = false}, "bg", 16, M.gui)
M.stroke(M.outfits.frame, "line")
M.outfits.scale = M.create("UIScale", {Parent = M.outfits.frame})
M.paint(M.studio.box("ImageLabel", {Position = UDim2.fromOffset(16, 11), Size = UDim2.fromOffset(28, 28)}, nil, nil, M.outfits.frame), "Image", "logo")
M.label({Text = "Outfits", Font = Enum.Font.BuilderSansBold, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(54, 10), Size = UDim2.fromOffset(200, 30), Parent = M.outfits.frame}, "text")
M.studio.button("Back", {Position = UDim2.fromOffset(778, 10), Size = UDim2.fromOffset(86, 30)}, "accent", "bg", M.outfits.frame, function() M.outfits.open(false) end)
M.outfits.input = M.studio.box("TextBox", {Position = UDim2.fromOffset(16, 56), Size = UDim2.fromOffset(730, 36), Text = "", PlaceholderText = "Paste an outfit code (MNV1:...)", Font = Enum.Font.BuilderSans, TextSize = 15, ClearTextOnFocus = false, ClipsDescendants = true}, "card", 9, M.outfits.frame)
M.paint(M.outfits.input, "TextColor3", "text")
M.paint(M.outfits.input, "PlaceholderColor3", "muted")
M.studio.button("Import", {Position = UDim2.fromOffset(756, 56), Size = UDim2.fromOffset(108, 36)}, "card", "text", M.outfits.frame, function()
	local code = string.gsub(M.outfits.input.Text, "%s", "")
	if not M.outfits.decode(code) then M.outfits.status.Text = "Invalid code" return end
	M.outfits.input.Text = ""
	M.outfits.add("Imported outfit", code)
end)
M.outfits.status = M.label({Text = "", TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(18, 98), Size = UDim2.fromOffset(600, 18), Parent = M.outfits.frame}, "muted")
M.outfits.grid = M.studio.box("ScrollingFrame", {Position = UDim2.fromOffset(16, 122), Size = UDim2.fromOffset(848, 404), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3}, nil, nil, M.outfits.frame)
M.create("UIGridLayout", {CellSize = UDim2.fromOffset(270, 302), CellPadding = UDim2.fromOffset(12, 12), SortOrder = Enum.SortOrder.LayoutOrder, Parent = M.outfits.grid})
M.create("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), Parent = M.outfits.grid})
M.outfits.empty = M.label({Text = "No outfits yet. Create a look in Avatar Studio and press Save", TextSize = 15, Position = UDim2.fromOffset(16, 300), Size = UDim2.fromOffset(848, 24), Parent = M.outfits.frame}, "muted")

M.studio.button("Save", {Position = UDim2.fromOffset(586, 10), Size = UDim2.fromOffset(84, 30)}, "card", "text", M.studio.frame, function()
	if #M.studio.items == 0 and not M.look.changed(M.look.draft) then M.studio.status.Text = "Nothing to save" return end
	local editing = M.outfits.editing
	if editing and table.find(M.outfits.list, editing) then
		editing.code = M.outfits.encode()
		M.studio.status.Text = M.outfits.store() and "Outfit updated" or "Updated until you close the script"
	else
		M.outfits.add("Outfit " .. (#M.outfits.list + 1), M.outfits.encode())
		M.studio.status.Text = "Saved to Outfits"
	end
end)

M.outfits.entry = M.studio.button("❖  Outfits", {Position = UDim2.fromOffset(0, 316), Size = UDim2.new(1, 0, 0, 34), ClipsDescendants = true}, "card", "text", M.side, function() M.outfits.open(true) end)

M.studio.applied = M.filters.default()
M.studio.library = {Favorite = {}, Recent = {}}
M.studio.libraryFile = "Minerva_library.json"

pcall(function()
	local saved = M.HttpService:JSONDecode(readfile(M.studio.libraryFile))
	for name, list in pairs(M.studio.library) do
		for _, item in ipairs(saved[name] or {}) do
			if type(item.Id) == "number" and type(item.kind) == "string" then table.insert(list, item) end
		end
	end
end)

function M.studio.listed(name, id)
	for i, item in ipairs(M.studio.library[name]) do
		if item.Id == id then return i end
	end
end

function M.studio.remember(name, item)
	local list = M.studio.library[name]
	local index = M.studio.listed(name, item.Id)
	if index then table.remove(list, index) end
	table.insert(list, 1, {Id = item.Id, kind = item.kind, sub = item.sub, ItemType = item.ItemType, Name = item.Name})
	if name == "Recent" and #list > 40 then table.remove(list) end
	pcall(function() writefile(M.studio.libraryFile, M.HttpService:JSONEncode(M.studio.library)) end)
end

function M.studio.favorite(item)
	local index = M.studio.listed("Favorite", item.Id)
	if index then
		table.remove(M.studio.library.Favorite, index)
		pcall(function() writefile(M.studio.libraryFile, M.HttpService:JSONEncode(M.studio.library)) end)
	else
		M.studio.remember("Favorite", item)
	end
	return index == nil
end

function M.studio.picker(item)
	local index, current = M.studio.find(item.Id)
	local chosen = {}
	for _, name in ipairs(M.body.order) do
		chosen[name] = not current or table.find(current.slots, "Part:" .. name) ~= nil
	end
	local shade = M.create("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false, ZIndex = 8, Parent = M.studio.frame}, {M.corner(16)})
	local box = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(340, 226), BackgroundColor3 = M.theme.bg, Text = "", AutoButtonColor = false, Parent = shade}, {M.corner(14)})
	M.create("TextLabel", {Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 22), BackgroundTransparency = 1, Text = "Choose body parts", Font = Enum.Font.BuilderSansBold, TextSize = 18, TextColor3 = M.theme.text, Parent = box})
	local function button(text, position, size, on, callback)
		local b = M.create("TextButton", {Position = position, Size = size, Text = text, Font = Enum.Font.BuilderSansBold, TextSize = 14, AutoButtonColor = false, BackgroundColor3 = on and M.theme.accent or M.theme.card, TextColor3 = on and M.theme.bg or M.theme.text, Parent = box}, {M.corner(8)})
		b.Activated:Connect(function() callback(b) end)
		return b
	end
	local labels = {Head = "Head", Torso = "Torso", LeftArm = "Left arm", RightArm = "Right arm", LeftLeg = "Left leg", RightLeg = "Right leg"}
	for i, name in ipairs(M.body.order) do
		button(labels[name], UDim2.fromOffset(16 + (i - 1) % 2 * 158, 46 + math.floor((i - 1) / 2) * 40), UDim2.fromOffset(150, 32), chosen[name], function(b)
			chosen[name] = not chosen[name]
			b.BackgroundColor3 = chosen[name] and M.theme.accent or M.theme.card
			b.TextColor3 = chosen[name] and M.theme.bg or M.theme.text
		end)
	end
	button("Cancel", UDim2.fromOffset(16, 176), UDim2.fromOffset(100, 34), false, function() shade:Destroy() end)
	button("Apply", UDim2.fromOffset(124, 176), UDim2.fromOffset(200, 34), true, function()
		if M.studio.busy then return end
		shade:Destroy()
		local parts = {}
		for _, name in ipairs(M.body.order) do
			if chosen[name] then table.insert(parts, name) end
		end
		index = M.studio.find(item.Id)
		if index then table.remove(M.studio.items, index) end
		if #parts > 0 then
			local copy = table.clone(item)
			copy.parts = parts
			if M.studio.add(copy) then M.studio.remember("Recent", copy) end
		end
		M.studio.wearing()
		M.studio.render()
	end)
end

function M.studio.filter()
	M.filters.set(false)
	M.filters.owner = "studio"
	M.filters.draft = table.clone(M.studio.applied)
	M.filters.refresh()
	for _, group in ipairs({M.filters.typeItems, M.filters.categoryItems, M.filters.bodyItems, M.filters.makeupItems}) do
		for _, object in ipairs(group) do object.Visible = false end
	end
	M.filters.side.Visible = false
	M.filters.rest.Position = UDim2.fromOffset(0, -68)
	M.filters.box.Size, M.filters.box.Position = UDim2.fromOffset(380, 376), UDim2.fromScale(0.5, 0.5)
	M.filters.shade.Parent = M.studio.frame
	M.filters.shade.Visible = true
	M.tween(M.filters.shade, 0.2, {BackgroundTransparency = 0.5})
	M.tween(M.filters.scale, 0.3, {Scale = 1}, Enum.EasingStyle.Back)
end

M.studio.button("Filters", {Position = UDim2.fromOffset(490, 10), Size = UDim2.fromOffset(84, 30)}, "card", "text", M.studio.frame, M.studio.filter)

M.island = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(180, 40), Text = "", AutoButtonColor = false, ClipsDescendants = true, Visible = false, Parent = M.gui}, {M.corner(20)})
M.paint(M.island, "BackgroundColor3", "bg")
M.isle = {bars = {}}
M.isle.glow = M.create("UIGradient", {Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.85), NumberSequenceKeypoint.new(1, 0)}), Parent = M.stroke(M.island, "text", 1.4)})
M.isle.logo = M.paint(M.create("ImageLabel", {Position = UDim2.fromOffset(8, 6), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, ScaleType = Enum.ScaleType.Fit, Parent = M.island}), "Image", "logo")
M.isle.title = M.label({Text = "Minerva", Font = Enum.Font.BuilderSansBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(46, 0), Size = UDim2.fromOffset(90, 40), Parent = M.island}, "text")
for i = 1, 4 do
	M.isle.bars[i] = M.paint(M.create("Frame", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(1, -38 + (i - 1) * 6, 0, 20), Size = UDim2.fromOffset(3, 4), BorderSizePixel = 0, Parent = M.island}, {M.corner(2)}), "BackgroundColor3", "accent")
end
M.emoteLabel = M.label({Text = "No emote", TextSize = 15, TextTransparency = 1, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(88, 36), Size = UDim2.fromOffset(230, 18), Parent = M.island}, "muted")
M.isle.chips = {}
for i, name in ipairs({"fps", "ping"}) do
	M.isle.chips[i] = M.label({Text = "--", Font = Enum.Font.BuilderSansBold, TextSize = 13, TextTransparency = 1, Position = UDim2.fromOffset(88 + (i - 1) * 84, 60), Size = UDim2.fromOffset(78, 22), Parent = M.island}, "text")
	M.create("UICorner", {CornerRadius = UDim.new(0, 11), Parent = M.isle.chips[i]})
	M.paint(M.isle.chips[i], "BackgroundColor3", "card")
	M.isle[name] = M.isle.chips[i]
end

M.minimized, M.full, M.closing, M.switching, M.expanded = false, false, false, false, false
M.offset = Vector2.zero
M.version = 0

function M.fit()
	local v = M.gui.AbsoluteSize
	return math.min(M.settings and M.settings.config.scale or 1, (v.X - 20) / 860, (v.Y - 20) / 540)
end

function M.clamp(value)
	local room = (M.gui.AbsoluteSize - Vector2.new(860, 540) * M.fit()) / 2
	local x, y = math.max(room.X, 0), math.max(room.Y, 0)
	return Vector2.new(math.clamp(value.X, -x, x), math.clamp(value.Y, -y, y))
end

function M.layout(time)
	if M.minimized then return end
	M.offset = M.clamp(M.offset)
	local size, position, targetScale = UDim2.fromOffset(860, 540), UDim2.new(0.5, M.offset.X, 0.5, M.offset.Y), M.fit()
	if M.full then
		size, position, targetScale = UDim2.new(1, -24, 1, -24), UDim2.fromScale(0.5, 0.5), 1
	end
	M.tween(M.window, time, {Size = size, Position = position})
	M.tween(M.scale, time, {Scale = targetScale})
end

function M.expand(state)
	M.expanded = state
	M.tween(M.island, 0.4, {Size = state and UDim2.fromOffset(340, 94) or UDim2.fromOffset(180, 40)}, Enum.EasingStyle.Back)
	M.tween(M.isle.logo, 0.4, {Position = state and UDim2.fromOffset(16, 17) or UDim2.fromOffset(8, 6), Size = state and UDim2.fromOffset(60, 60) or UDim2.fromOffset(28, 28)})
	M.tween(M.isle.title, 0.4, {Position = state and UDim2.fromOffset(88, 8) or UDim2.fromOffset(46, 0), Size = state and UDim2.fromOffset(120, 28) or UDim2.fromOffset(90, 40)})
	M.tween(M.emoteLabel, 0.3, {TextTransparency = state and 0 or 1})
	for _, chip in ipairs(M.isle.chips) do M.tween(chip, 0.3, {TextTransparency = state and 0 or 1, BackgroundTransparency = state and 0 or 1}) end
end

M.connect(M.minButton.Activated, function()
	if M.minimized or M.closing or M.switching then return end
	M.minimized = true
	M.version += 1
	local current = M.version
	M.search:ReleaseFocus()
	M.frame.Visible = false
	M.settings.page.Visible = false
	M.settings.cancel()
	M.tween(M.window, 0.45, {Size = UDim2.fromOffset(180, 40), Position = UDim2.new(0.5, 0, 0, 28)})
	M.tween(M.scale, 0.45, {Scale = 1})
	task.delay(0.4, function()
		if current ~= M.version then return end
		M.window.Visible = false
		M.expand(false)
		M.island.Visible = true
	end)
end)

function M.restore()
	M.minimized, M.expanded = false, false
	M.version += 1
	M.island.Visible = false
	M.window.Visible = true
	M.settings.sync()
	M.layout(0.5)
end

function M.hover()
	return M.UserInputService.MouseEnabled and M.UserInputService:GetLastInputType() ~= Enum.UserInputType.Touch
end

M.connect(M.island.MouseEnter, function() if M.hover() then M.expand(true) end end)
M.connect(M.island.MouseLeave, function() if M.hover() then M.expand(false) end end)
M.connect(M.island.Activated, function(input)
	if input and input.UserInputType == Enum.UserInputType.Touch and not M.expanded then
		M.expand(true)
		local current = M.version
		task.delay(4, function()
			if current == M.version and M.minimized and M.expanded then M.expand(false) end
		end)
	else
		M.restore()
	end
end)

M.movement = {idle = true, walk = true, run = true, jump = true, fall = true, climb = true, sit = true, swim = true, swimidle = true, toolnone = true, toolslash = true, toollunge = true, mood = true}
M.names = {}

function M.assetId(text)
	return tonumber(string.match(text or "", "%d+"))
end

function M.currentEmote()
	local character = M.player.Character
	if M.emotes.track and M.emotes.track.IsPlaying then return M.emotes.playing end
	local animator = character and character:FindFirstChildWhichIsA("Animator", true)
	if not animator then return "No emote" end
	local known = {}
	local animate = character:FindFirstChild("Animate")
	for _, folder in ipairs(animate and animate:GetChildren() or {}) do
		for _, animation in ipairs(folder:GetChildren()) do
			if animation:IsA("Animation") then known[M.assetId(animation.AnimationId) or 0] = folder.Name end
		end
	end
	for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
		local id = track.Animation and M.assetId(track.Animation.AnimationId)
		local folder = id and known[id]
		if id and not M.movement[folder] and track.Priority ~= Enum.AnimationPriority.Core then
			if folder then return folder end
			if M.names[id] == nil then
				M.names[id] = false
				task.spawn(function()
					local ok, info = pcall(M.MarketplaceService.GetProductInfo, M.MarketplaceService, id)
					M.names[id] = ok and info.Name or track.Name
				end)
			end
			return M.names[id] or "Loading..."
		end
	end
	return "No emote"
end

M.frames, M.elapsed = 0, 0

M.connect(M.RunService.RenderStepped, function(delta)
	M.frames += 1
	if M.island.Visible then
		local clock, playing = os.clock(), M.emoteLabel.Text ~= "No emote"
		M.isle.glow.Rotation = clock * 90 % 360
		for i, bar in ipairs(M.isle.bars) do
			bar.Size = UDim2.fromOffset(3, playing and 5 + math.abs(math.sin(clock * 5 + i * 1.3)) * 13 or 4)
		end
	end
	M.elapsed += delta
	if M.elapsed < 0.5 then return end
	if M.island.Visible then
		local ok, ping = pcall(function() return M.Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		M.isle.fps.Text = math.round(M.frames / M.elapsed) .. " FPS"
		M.isle.ping.Text = ok and math.round(ping) .. " ms" or "-- ms"
		M.emoteLabel.Text = M.currentEmote()
	end
	M.frames, M.elapsed = 0, 0
end)

M.connect(M.fullButton.Activated, function()
	M.full = not M.full
	M.tween(M.square, 0.35, {Size = M.full and UDim2.fromOffset(8, 8) or UDim2.fromOffset(12, 12)}, Enum.EasingStyle.Back)
	M.layout(0.55)
end)

M.connect(M.themeButton.Activated, function()
	if M.switching or M.closing or M.minimized then return end
	M.switching = true
	local nextName = M.themeName == "Dark" and "Light" or "Dark"
	local nextTheme = M.Themes[nextName]
	local s = M.scale.Scale
	local origin = (M.themeButton.AbsolutePosition + M.themeButton.AbsoluteSize / 2 - M.window.AbsolutePosition) / s
	local diameter = M.window.AbsoluteSize.Magnitude / s * 2.2

	local overlay = M.create("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 10, Parent = M.window}, {M.corner(16)})
	local circle = M.create("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(origin.X, origin.Y), Size = UDim2.fromOffset(0, 0), BackgroundColor3 = nextTheme.bg, BorderSizePixel = 0, Parent = overlay}, {
		M.create("UICorner", {CornerRadius = UDim.new(1, 0)}),
	})

	M.tween(M.half, 0.7, {Rotation = M.half.Rotation + 180}, Enum.EasingStyle.Back)
	M.tween(circle, 0.55, {Size = UDim2.fromOffset(diameter, diameter)}, Enum.EasingStyle.Quart, Enum.EasingDirection.InOut).Completed:Wait()
	if not M.gui.Parent then return end

	M.themeName, M.theme = nextName, nextTheme
	for _, item in ipairs(M.registry) do item[1][item[2]] = M.theme[item[3]] end
	M.emotes.repaint()
	M.paintTabs(0)
	M.settings.themed(nextName)

	M.tween(overlay, 0.35, {GroupTransparency = 1}).Completed:Wait()
	overlay:Destroy()
	M.switching = false
end)

M.connect(M.closeButton.Activated, function()
	if M.closing then return end
	M.closing = true
	M.tween(M.scale, 0.35, {Scale = 0}, Enum.EasingStyle.Back, Enum.EasingDirection.In).Completed:Wait()
	M.gui:Destroy()
end)


M.settings = {open = false, tab = "Appearance", key = "bg", token = 0, refreshers = {}, pages = {}, tabs = {}, file = "Minerva_config.json"}
M.settings.config = {theme = "Dark", colors = {Dark = {}, Light = {}}, scale = 1, background = "", dim = 0.4, presets = {}, binds = {toggle = "RightControl"}, themes = {}, walls = {}, panel = 0, wheel = {}, wheelStyle = "Radial", wheelBound = false, autoWear = false, rewear = true}
M.settings.logos = {M.Themes.Dark.logo, M.Themes.Light.logo}
pcall(function()
	for key, value in pairs(M.HttpService:JSONDecode(readfile(M.settings.file))) do
		if type(value) == type(M.settings.config[key]) or key == "lastEmote" and type(value) == "table" or key == "lastOutfit" and type(value) == "string" then M.settings.config[key] = value end
	end
end)

function M.settings.store()
	return (pcall(function() writefile(M.settings.file, M.HttpService:JSONEncode(M.settings.config)) end))
end

function M.settings.refresh()
	for _, refresh in ipairs(M.settings.refreshers) do refresh() end
end

M.settings.keys = {{"bg", "Background"}, {"card", "Surface"}, {"text", "Text"}, {"accent", "Accent"}, {"line", "Lines"}, {"muted", "Muted text"}}
M.settings.presets = {}
for _, p in ipairs({
	{"Dark", "000000", "141414", "303030", "ffffff", "9a9a9a", "ffffff"},
	{"Light", "ffffff", "f2f2f2", "dadada", "000000", "6e6e6e", "000000"},
	{"Blue", "0c1626", "172942", "274066", "dcebff", "8ba3c4", "8cc4f5"},
	{"Purple", "161226", "241e3d", "3a3160", "efe8ff", "9d93bd", "c3acf5"},
	{"Red", "170d0f", "2a171a", "48282c", "f8e1e1", "b08e90", "ef7b7b"},
	{"Orange", "1b120c", "2e2018", "4a3526", "f7e8dc", "b09a89", "e3b18c"},
	{"Pink", "1a0f17", "2c1b27", "482d40", "f8e6ee", "ad90a1", "e0a8c2"},
	{"Sakura", "fdf1f5", "fffafc", "efd3de", "2b1d24", "8d6f7b", "d97f9e"},
	{"Green", "0b1611", "142a20", "234435", "dcf5e6", "86a896", "7edc9f"},
	{"Teal", "091718", "12292b", "1f4447", "d8f5f2", "84a9a7", "68d4cc"},
	{"Cyan", "09161c", "112833", "1d4251", "d7f2fc", "83a7b6", "5fcfea"},
	{"Yellow", "181309", "2a2210", "46391a", "f7efd8", "ac9f7c", "f2cf6b"},
	{"Indigo", "100f24", "1b1a3a", "2e2c5e", "e5e6fc", "9092ba", "9aa2f0"},
}) do
	local colors = {bg = p[2], card = p[3], line = p[4], text = p[5], muted = p[6], accent = p[7]}
	table.insert(M.settings.presets, {name = p[1], colors = colors})
end

M.settings.panels = setmetatable({}, {__mode = "k"})

function M.settings.clearness(object)
	local color = object.BackgroundColor3
	local solid = color == M.theme.accent or color == M.theme.text
	object.BackgroundTransparency = solid and 0 or M.settings.config.panel
end

function M.settings.track(object)
	if M.settings.panels[object] or not object.Parent or not object:IsA("GuiObject") or object:GetAttribute("MinervaSolid") then return end
	local color = object.BackgroundColor3
	if object.BackgroundTransparency ~= 0 or not (color == M.theme.card or color == M.theme.accent and object:IsA("TextButton")) then return end
	M.settings.panels[object] = true
	object:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() M.settings.clearness(object) end)
	M.settings.clearness(object)
end

function M.settings.transparency()
	for object in pairs(M.settings.panels) do
		if object.Parent then M.settings.clearness(object) end
	end
end

function M.settings.build(name, colors)
	local theme = M.Themes[name] or {}
	for _, key in ipairs(M.settings.keys) do
		local ok, color = pcall(Color3.fromHex, colors[key[1]] or "")
		theme[key[1]] = ok and color or M.Themes.Dark[key[1]]
	end
	theme.logo = M.settings.logos[theme.bg.R + theme.bg.G + theme.bg.B > 1.5 and 2 or 1]
	M.Themes[name] = theme
	return theme
end

function M.settings.paint(name)
	M.themeName, M.theme = name, M.Themes[name]
	for _, item in ipairs(M.registry) do item[1][item[2]] = M.theme[item[3]] end
	M.emotes.repaint()
	M.paintTabs(0)
	M.settings.refresh()
end

function M.settings.theme()
	M.settings.paint(M.Themes[M.settings.config.theme] and M.settings.config.theme or "Dark")
end

function M.settings.themed(name)
	M.settings.config.theme = name
	M.settings.refresh()
	M.settings.store()
end

M.settings.assets = {}

function M.settings.resolve(source)
	local found = M.settings.assets[source]
	if found then return found[1], found[2] end
	local asset, video
	if string.match(source, "^https?://") then
		local hash = 0
		for i = 1, #source do hash = (hash * 31 + string.byte(source, i)) % 2147483647 end
		local base, file, ext = "Minerva_bg_" .. hash, nil, nil
		for _, e in ipairs({"png", "jpg", "webm", "mp4"}) do
			if isfile and isfile(base .. "." .. e) then file, ext = base .. "." .. e, e end
		end
		if not file then
			local data = game:HttpGet(source)
			ext = string.sub(data, 1, 4) == "\26\69\223\163" and "webm" or string.sub(data, 5, 8) == "ftyp" and "mp4" or string.sub(data, 2, 4) == "PNG" and "png" or string.sub(data, 1, 2) == "\255\216" and "jpg"
			assert(ext)
			file = base .. "." .. ext
			writefile(file, data)
		end
		asset, video = (getcustomasset or getsynasset)(file), ext == "webm" or ext == "mp4"
	else
		local id = assert(M.assetId(source))
		local info = M.MarketplaceService:GetProductInfo(id)
		video = info.AssetTypeId == 62
		asset = "rbxassetid://" .. id
		if info.AssetTypeId == 13 then asset = game:GetObjects(asset)[1].Texture end
	end
	M.settings.assets[source] = {asset, video}
	return asset, video
end

function M.settings.background()
	M.settings.token += 1
	local token, source = M.settings.token, M.settings.config.background
	if M.settings.wall then M.settings.wall:Destroy() M.settings.wall = nil end
	if source == "" then return end
	task.spawn(function()
		local ok = pcall(function()
			local asset, video = M.settings.resolve(source)
			if token ~= M.settings.token or not M.gui.Parent then return end
			local props = {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 0, Parent = M.window}
			props[video and "Video" or "Image"] = asset
			if video then props.Looped, props.Volume = true, 0 else props.ScaleType = Enum.ScaleType.Crop end
			M.settings.wall = M.create(video and "VideoFrame" or "ImageLabel", props, {M.corner(16)})
			if video then M.settings.wall:Play() end
			M.settings.shade = M.create("Frame", {Size = UDim2.fromScale(1, 1), BorderSizePixel = 0, BackgroundColor3 = M.theme.bg, BackgroundTransparency = 1 - M.settings.config.dim, Parent = M.settings.wall}, {M.corner(16)})
		end)
		if token == M.settings.token and M.settings.status then M.settings.status.Text = ok and "" or "Can't load this background" end
	end)
end

table.insert(M.settings.refreshers, function()
	if M.settings.wall then M.settings.shade.BackgroundColor3 = M.theme.bg end
end)

function M.settings.apply()
	M.settings.theme()
	M.settings.transparency()
	M.settings.background()
	M.layout(0.3)
end

function M.settings.custom(name)
	for i, theme in ipairs(M.settings.config.themes) do
		if theme.name == name then return theme, i end
	end
end

function M.settings.encode()
	local c, out = M.settings.config, {}
	for _, key in ipairs({"theme", "scale", "background", "dim", "panel"}) do out[key] = c[key] end
	out.custom = M.settings.custom(c.theme)
	return "MNVC1:" .. M.HttpService:JSONEncode(out)
end

function M.settings.import(code)
	local json = string.match(code, "^%s*MNVC1:(.+)$")
	local ok, data = pcall(M.HttpService.JSONDecode, M.HttpService, json or "")
	if not (json and ok and type(data) == "table") then return false end
	local c, custom = M.settings.config, data.custom
	for _, key in ipairs({"theme", "scale", "background", "dim", "panel"}) do
		if type(data[key]) == type(c[key]) then c[key] = data[key] end
	end
	if type(custom) == "table" and type(custom.name) == "string" and type(custom.colors) == "table" then
		local reserved = false
		for _, preset in ipairs(M.settings.presets) do reserved = reserved or preset.name == custom.name end
		if not reserved then
			local old, i = M.settings.custom(custom.name)
			c.themes[i or #c.themes + 1] = {name = custom.name, colors = custom.colors}
			M.settings.build(custom.name, custom.colors)
		end
	end
	c.scale, c.dim, c.panel = math.clamp(c.scale, 0.6, 1.3), math.clamp(c.dim, 0, 1), math.clamp(c.panel, 0, 1)
	if c.background ~= "" and not table.find(c.walls, c.background) then table.insert(c.walls, c.background) end
	M.settings.apply()
	M.settings.store()
	if M.settings.redraw then M.settings.redraw() M.settings.walls() end
	return true
end

function M.settings.clear()
	M.outfits.takeOff()
	local character = M.player.Character
	for id in pairs(table.clone(M.body.worn)) do M.body.drop(id) end
	table.clear(M.body.pending)
	if character then
		M.body.restoreHair(character)
		M.body.reflow(character)
	end
	for id in pairs(table.clone(M.makeup.worn)) do M.makeup.drop(id) end
	for _, piece in pairs(M.accessories.worn) do piece:Destroy() end
	table.clear(M.accessories.worn)
	for _, piece in pairs(M.clothing.worn) do piece:Destroy() end
	table.clear(M.clothing.worn)
	for _, original in pairs(M.clothing.hidden) do
		if character then pcall(function() original.Parent = character end) end
	end
	table.clear(M.clothing.hidden)
	M.emotes.stop()
	task.spawn(M.packs.reset)
end

M.connect(M.player.CharacterRemoving, function()
	if not M.settings.config.rewear then
		table.clear(M.body.worn)
		table.clear(M.body.pending)
		M.packs.equipped, M.outfits.active, M.settings.saved = nil, nil, nil
		return
	end
	local saved = {accessories = {}, clothing = {}, makeup = {}}
	for id, piece in pairs(M.accessories.worn) do
		if piece:IsA("Accessory") then saved.accessories[id] = piece:Clone() end
	end
	for slot, piece in pairs(M.clothing.worn) do saved.clothing[slot] = piece:Clone() end
	for id, list in pairs(M.makeup.worn) do
		saved.makeup[id] = {}
		for _, piece in ipairs(list) do table.insert(saved.makeup[id], piece:Clone()) end
	end
	M.settings.saved = saved
end)

M.connect(M.player.CharacterAdded, function(character)
	local saved = M.settings.saved
	if not saved or not character:WaitForChild("Humanoid", 10) then return end
	local deadline = os.clock() + 8
	while not M.player:HasAppearanceLoaded() and os.clock() < deadline do task.wait(0.1) end
	task.wait(2)
	if character ~= M.player.Character or M.settings.saved ~= saved or not M.gui.Parent then return end
	M.settings.saved = nil
	local function unweld(piece)
		for _, object in ipairs(piece:GetDescendants()) do
			if object:IsA("JointInstance") then object:Destroy() end
		end
		return piece
	end
	for id, piece in pairs(saved.accessories) do
		if M.accessories.attach(character, unweld(piece)) then M.accessories.worn[id] = piece end
	end
	for _, piece in pairs(saved.clothing) do M.clothing.put(character, unweld(piece)) end
	local head = character:FindFirstChild("Head")
	for id, list in pairs(saved.makeup) do
		for _, piece in ipairs(list) do
			if piece:IsA("Decal") then piece.Parent = head else M.accessories.attach(character, unweld(piece)) end
		end
		M.makeup.worn[id] = list
	end
end)

M.settings.play = M.emotes.play
function M.emotes.play()
	local item = M.emotes.selected
	if item then
		M.settings.config.lastEmote = {Id = item.Id, Name = item.Name}
		M.settings.store()
	end
	M.settings.play()
end

M.settings.wear = M.outfits.apply
function M.outfits.apply(saved)
	M.settings.config.lastOutfit = saved.code
	M.settings.store()
	M.settings.wear(saved)
end

M.settings.actions = {
	{"toggle", "Show / hide menu", function() M.gui.Enabled = not M.gui.Enabled end},
	{"play", "Play last emote", function()
		local keep = M.emotes.selected
		M.emotes.selected = M.settings.config.lastEmote
		M.settings.play()
		M.emotes.selected = keep
	end},
	{"stop", "Stop emote", function() M.emotes.stop() end},
	{"studio", "Open / close Avatar Studio", function()
		if M.minimized or M.outfits.frame.Visible or M.copy.frame.Visible then return end
		M.studio.open(not M.studio.frame.Visible)
	end},
	{"clear", "Take off everything", function() M.settings.clear() end},
}

M.settings.page = M.studio.box("Frame", {Position = UDim2.fromOffset(0, 48), Size = UDim2.new(1, 0, 1, -48), Visible = false}, nil, nil, M.window)
M.settings.nav = M.studio.box("Frame", {Position = UDim2.fromOffset(12, 6), Size = UDim2.new(0, 160, 1, -18)}, nil, nil, M.settings.page)
M.settings.marker = M.studio.box("Frame", {Size = UDim2.new(1, 0, 0, 40)}, "card", 10, M.settings.nav)
M.studio.box("Frame", {Position = UDim2.fromOffset(0, 11), Size = UDim2.fromOffset(3, 18)}, "accent", 2, M.settings.marker)

function M.settings.make(class, props, radius, parent)
	props.Parent, props.BorderSizePixel = parent, 0
	return M.create(class, props, radius and {M.corner(radius)} or nil)
end

function M.settings.text(text, x, y, w, parent, size, color)
	return M.label({Text = text, Font = size and size < 14 and Enum.Font.BuilderSans or Enum.Font.BuilderSansBold, TextSize = size or 15, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 20), Parent = parent}, color or "text")
end

function M.settings.card(page, height, title, hint)
	M.settings.order += 1
	local card = M.studio.box("Frame", {LayoutOrder = M.settings.order, Size = UDim2.new(1, -10, 0, height)}, "card", 14, page)
	if title then M.settings.text(title, 18, hint and 13 or 18, 360, card, 16) end
	if hint then M.settings.text(hint, 18, 34, 380, card, 13, "muted") end
	return card
end

function M.settings.action(text, x, y, w, parent, main, callback)
	local b = M.studio.button(text, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -x, 0, y), Size = UDim2.fromOffset(w, 34)}, main and "accent" or "line", main and "bg" or "text", parent, callback)
	b.TextSize = 14
	return b
end

function M.settings.input(y, right, hint, card)
	local box = M.studio.box("TextBox", {Position = UDim2.fromOffset(18, y), Size = UDim2.new(1, -right - 18, 0, 34), Text = "", PlaceholderText = hint, Font = Enum.Font.BuilderSans, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true}, "bg", 9, card)
	M.create("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = box})
	M.paint(box, "TextColor3", "text")
	M.paint(box, "PlaceholderColor3", "muted")
	return box
end

function M.settings.slider(x, y, w, parent, low, high, get, set, release, format)
	local label = M.settings.text("", x + w + 16, y, 70, parent, 14)
	local hit = M.settings.make("TextButton", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 20), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, nil, parent)
	local track = M.studio.box("Frame", {Position = UDim2.fromOffset(0, 7), Size = UDim2.new(1, 0, 0, 6)}, "line", 3, hit)
	local fill = M.studio.box("Frame", {Size = UDim2.fromScale(0, 1)}, "accent", 3, track)
	local knob = M.studio.box("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5), Size = UDim2.fromOffset(16, 16)}, "accent", 8, fill)
	M.stroke(knob, "card", 3)
	local function show()
		fill.Size = UDim2.fromScale(math.clamp((get() - low) / (high - low), 0, 1), 1)
		label.Text = format(get())
	end
	local left, width = 0, 1
	local function move(position)
		set(low + (high - low) * math.clamp((position.X - left) / width, 0, 1))
		show()
	end
	M.connect(hit.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			left, width = hit.AbsolutePosition.X, hit.AbsoluteSize.X
			M.settings.drag = {move = move, release = release}
			move(input.Position)
		end
	end)
	table.insert(M.settings.refreshers, show)
end

function M.settings.toggle(page, title, hint, get, set)
	local card = M.settings.card(page, 66, title, hint)
	local pill = M.settings.make("TextButton", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.5, 0), Size = UDim2.fromOffset(46, 26), Text = "", AutoButtonColor = false}, 13, card)
	local knob = M.settings.make("Frame", {AnchorPoint = Vector2.new(0, 0.5), Size = UDim2.fromOffset(20, 20)}, 10, pill)
	M.connect(pill.Activated, function()
		set(not get())
		M.settings.store()
		M.settings.refresh()
	end)
	table.insert(M.settings.refreshers, function()
		pill.BackgroundColor3 = get() and M.theme.accent or M.theme.line
		knob.BackgroundColor3 = get() and M.theme.bg or M.theme.muted
		M.tween(knob, 0.25, {Position = UDim2.new(0, get() and 23 or 3, 0.5, 0)})
	end)
end

function M.settings.select(tab)
	M.settings.tab = tab
	for name, parts in pairs(M.settings.tabs) do
		M.settings.pages[name].Visible = name == tab
		parts.text.TextColor3 = M.theme[name == tab and "text" or "muted"]
		if name == tab then M.tween(M.settings.marker, 0.35, {Position = UDim2.fromOffset(0, parts.y)}) end
	end
	local page = M.settings.pages[tab]
	page.Position = UDim2.fromOffset(188, 22)
	M.tween(page, 0.3, {Position = UDim2.fromOffset(188, 6)})
	M.settings.refresh()
end

table.insert(M.settings.refreshers, function()
	for name, parts in pairs(M.settings.tabs) do
		parts.text.TextColor3 = M.theme[name == M.settings.tab and "text" or "muted"]
	end
end)

M.settings.order = 0
do
	local icons = {
		Appearance = {{2, 2, 16, 16, 8}, {10, 4, 6, 12, 3, true}},
		Config = {{2, 4, 16, 2, 1}, {2, 9, 16, 2, 1}, {2, 14, 16, 2, 1}, {12, 2, 5, 6, 2}, {4, 12, 5, 6, 2}},
		Binds = {{1, 4, 18, 12, 3}, {4, 7, 3, 3, 1, true}, {9, 7, 3, 3, 1, true}, {14, 7, 3, 3, 1, true}, {5, 12, 10, 2, 1, true}},
		Wheel = {{7, 0, 6, 6, 3}, {14, 7, 6, 6, 3}, {7, 14, 6, 6, 3}, {0, 7, 6, 6, 3}},
		Misc = {{2, 2, 7, 7, 2}, {11, 2, 7, 7, 2}, {2, 11, 7, 7, 2}, {11, 11, 7, 7, 2}},
	}
	for i, name in ipairs({"Appearance", "Config", "Binds", "Wheel", "Misc"}) do
		local y = (i - 1) * 46
		local tab = M.settings.make("TextButton", {Position = UDim2.fromOffset(0, y), Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, Text = "", ZIndex = 2}, nil, M.settings.nav)
		for _, r in ipairs(icons[name]) do
			M.studio.box("Frame", {Position = UDim2.fromOffset(12 + r[1], 10 + r[2]), Size = UDim2.fromOffset(r[3], r[4])}, r[6] and "bg" or "text", r[5], tab)
		end
		M.settings.tabs[name] = {y = y, text = M.settings.text(name, 44, 10, 110, tab, 16)}
		M.bounce(tab)
		M.connect(tab.Activated, function() M.settings.select(name) end)
		local page = M.studio.box("ScrollingFrame", {Position = UDim2.fromOffset(188, 6), Size = UDim2.new(1, -196, 1, -16), Visible = false, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3}, nil, nil, M.settings.page)
		M.create("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page})
		M.settings.pages[name] = page
		M.settings.card(page, 34).BackgroundTransparency = 1
		M.settings.text(name, 2, 2, 300, page:FindFirstChildOfClass("Frame"), 24)
	end
end

function M.settings.hsv(parent)
	local function close()
		if M.settings.picker then M.settings.picker:Destroy() M.settings.picker = nil end
	end
	return close, function(start, changed)
		close()
		local h, s, v = start:ToHSV()
		local box = M.settings.make("TextButton", {Position = UDim2.fromOffset(20, 140), Size = UDim2.fromOffset(280, 280), BackgroundColor3 = M.theme.card, Text = "", AutoButtonColor = false, ZIndex = 3}, 12, parent)
		M.settings.picker = box
		M.create("UIStroke", {Color = M.theme.line, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = box})
		box:SetAttribute("MinervaSolid", true)
		M.settings.make("TextLabel", {Position = UDim2.fromOffset(12, 6), Size = UDim2.fromOffset(200, 24), BackgroundTransparency = 1, Text = "Pick color", TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.BuilderSansBold, TextSize = 14, TextColor3 = M.theme.text}, nil, box)
		local done = M.settings.make("TextButton", {Position = UDim2.fromOffset(214, 6), Size = UDim2.fromOffset(56, 24), BackgroundColor3 = M.theme.accent, TextColor3 = M.theme.bg, Text = "Done", Font = Enum.Font.BuilderSansBold, TextSize = 13}, 7, box)
		done.Activated:Connect(close)
		local square = M.settings.make("TextButton", {Position = UDim2.fromOffset(10, 36), Size = UDim2.fromOffset(260, 130), Text = "", AutoButtonColor = false}, 8, box)
		for _, data in ipairs({{Color3.new(1, 1, 1), 0, 0}, {Color3.new(0, 0, 0), 1, 90}}) do
			local layer = M.settings.make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = data[1]}, 8, square)
			M.create("UIGradient", {Rotation = data[3], Transparency = NumberSequence.new(data[2], 1 - data[2]), Parent = layer})
		end
		local dot = M.settings.make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, ZIndex = 2}, 7, square)
		M.create("UIStroke", {Color = Color3.new(1, 1, 1), Thickness = 2.5, Parent = dot})
		local preview = M.settings.make("Frame", {Position = UDim2.fromOffset(12, 176), Size = UDim2.fromOffset(30, 30)}, 15, box)
		local hue = M.settings.make("TextButton", {Position = UDim2.fromOffset(54, 185), Size = UDim2.fromOffset(214, 12), BackgroundColor3 = Color3.new(1, 1, 1), Text = "", AutoButtonColor = false}, 6, box)
		local points = {}
		for i = 0, 6 do table.insert(points, ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(i / 6 % 1, 1, 1))) end
		M.create("UIGradient", {Color = ColorSequence.new(points), Parent = hue})
		local knob = M.settings.make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = Color3.new(1, 1, 1)}, 8, hue)
		local fields = {}
		local function show(send)
			local color = Color3.fromHSV(h, s, v)
			square.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
			preview.BackgroundColor3 = color
			dot.Position, knob.Position = UDim2.fromScale(s, 1 - v), UDim2.fromScale(h, 0.5)
			for i, channel in ipairs({"R", "G", "B"}) do fields[i].Text = tostring(math.round(color[channel] * 255)) end
			if send then changed(color) end
		end
		for i, channel in ipairs({"R", "G", "B"}) do
			local field = M.settings.make("TextBox", {Position = UDim2.fromOffset(10 + (i - 1) * 90, 218), Size = UDim2.fromOffset(80, 30), BackgroundColor3 = M.theme.bg, TextColor3 = M.theme.text, Font = Enum.Font.Code, TextSize = 14, Text = "", ClearTextOnFocus = false}, 8, box)
			fields[i] = field
			M.settings.make("TextLabel", {Position = UDim2.fromOffset(10 + (i - 1) * 90, 254), Size = UDim2.fromOffset(80, 16), BackgroundTransparency = 1, Text = channel, Font = Enum.Font.BuilderSansBold, TextSize = 13, TextColor3 = M.theme.muted}, nil, box)
			field.FocusLost:Connect(function()
				local rgb = {}
				for n = 1, 3 do rgb[n] = math.clamp(tonumber(fields[n].Text) or 0, 0, 255) end
				h, s, v = Color3.fromRGB(table.unpack(rgb)):ToHSV()
				show(true)
			end)
		end
		for _, pair in ipairs({{square, function(x, y) s, v = x, 1 - y end}, {hue, function(x) h = math.min(x, 0.999) end}}) do
			local object, set = pair[1], pair[2]
			local function move(position)
				local rel = (Vector2.new(position.X, position.Y) - object.AbsolutePosition) / object.AbsoluteSize
				set(math.clamp(rel.X, 0, 1), math.clamp(rel.Y, 0, 1))
				show(true)
			end
			object.InputBegan:Connect(function(input)
				if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
					M.settings.drag = {move = move}
					move(input.Position)
				end
			end)
		end
		show(false)
	end
end

function M.settings.cancel()
	if not M.settings.editor then return end
	M.settings.editor:Destroy()
	M.settings.editor, M.settings.picker, M.settings.drag = nil, nil, nil
	M.settings.theme()
end

function M.settings.edit(existing)
	M.settings.cancel()
	local config = M.settings.config
	local colors = {}
	for _, key in ipairs(M.settings.keys) do
		colors[key[1]] = existing and existing.colors[key[1]] or M.theme[key[1]]:ToHex()
	end
	local panel = M.settings.make("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 52), Size = UDim2.fromOffset(320, 478), Text = "", AutoButtonColor = false, ZIndex = 9}, 14, M.window)
	M.settings.editor = panel
	local function themed(object, property, key)
		table.insert(M.settings.live, {object, property, key})
		return object
	end
	M.settings.live = {}
	themed(panel, "BackgroundColor3", "bg")
	themed(M.create("UIStroke", {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = panel}), "Color", "line")
	local function text(value, x, y, w, size, key, parent)
		return themed(M.settings.make("TextLabel", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 20), BackgroundTransparency = 1, Text = value, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.BuilderSansBold, TextSize = size}, nil, parent or panel), "TextColor3", key)
	end
	local function button(value, x, y, w, bg, fg, parent, callback)
		local b = M.settings.make("TextButton", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 34), Text = value, Font = Enum.Font.BuilderSansBold, TextSize = 14, AutoButtonColor = false}, 9, parent or panel)
		themed(themed(b, "BackgroundColor3", bg), "TextColor3", fg)
		b.Activated:Connect(callback)
		return b
	end
	local function field(value, x, y, w, parent)
		local box = M.settings.make("TextBox", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 30), Text = value, Font = Enum.Font.Code, TextSize = 14, ClearTextOnFocus = false}, 8, parent or panel)
		return themed(themed(box, "BackgroundColor3", "line"), "TextColor3", "text")
	end
	text(existing and "Edit Theme" or "New Theme", 20, 16, 260, 20, "text")
	text("Changes preview live", 20, 38, 260, 13, "muted")
	local nameBox = field(existing and existing.name or "Custom " .. (#config.themes + 1), 20, 68, 280)
	local close, open = M.settings.hsv(panel)
	panel.Activated:Connect(close)
	button("×", 270, 14, 32, "card", "text", nil, M.settings.cancel).TextSize = 22
	local hexes, pages, swatches = {}, {}, {}
	local function preview()
		M.settings.build("~edit", colors)
		M.settings.paint("~edit")
		for _, item in ipairs(M.settings.live) do item[1][item[2]] = M.theme[item[3]] end
		for key, box in pairs(hexes) do
			box.Text = "#" .. colors[key]
			swatches[key].BackgroundColor3 = M.theme[key]
		end
	end
	for p, name in ipairs({"Basic", "Advanced"}) do
		pages[name] = M.settings.make("Frame", {Position = UDim2.fromOffset(20, 148), Size = UDim2.fromOffset(280, 250), BackgroundTransparency = 1, Visible = p == 1}, nil, panel)
		button(name, 20 + (p - 1) * 142, 106, 138, "card", "text", nil, function()
			close()
			for other, page in pairs(pages) do page.Visible = other == name end
		end)
	end
	for i, key in ipairs(M.settings.keys) do
		local page = pages[i <= 4 and "Basic" or "Advanced"]
		local row = themed(M.settings.make("Frame", {Position = UDim2.fromOffset(0, ((i - 1) % 4) * 56), Size = UDim2.fromOffset(280, 48)}, 10, page), "BackgroundColor3", "card")
		text(key[2], 14, 14, 110, 15, "text", row)
		local swatch = M.settings.make("TextButton", {Position = UDim2.fromOffset(144, 9), Size = UDim2.fromOffset(30, 30), Text = "", AutoButtonColor = false}, 8, row)
		themed(M.create("UIStroke", {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = swatch}), "Color", "line")
		swatches[key[1]] = swatch
		hexes[key[1]] = field("", 182, 9, 88, row)
		swatch.Activated:Connect(function()
			open(M.theme[key[1]], function(color)
				colors[key[1]] = color:ToHex()
				preview()
			end)
		end)
		hexes[key[1]].FocusLost:Connect(function()
			local hex = string.match(hexes[key[1]].Text, "^#?(%x%x%x%x%x%x)$")
			colors[key[1]] = hex or colors[key[1]]
			preview()
		end)
	end
	button("Cancel", 20, 428, 130, "card", "text", nil, M.settings.cancel)
	button(existing and "Save" or "Add", 160, 428, 140, "accent", "bg", nil, function()
		local name = string.sub(nameBox.Text, 1, 18)
		if name == "" or string.sub(name, 1, 1) == "~" then name = "Custom" end
		local function taken()
			for _, preset in ipairs(M.settings.presets) do
				if preset.name == name then return true end
			end
			local other = M.settings.custom(name)
			return other ~= nil and other ~= existing
		end
		while taken() do name ..= "+" end
		local target = existing or {}
		target.name, target.colors = name, table.clone(colors)
		if not existing then table.insert(config.themes, target) end
		M.settings.build(name, colors)
		config.theme = name
		M.settings.store()
		M.settings.cancel()
		M.settings.redraw()
	end)
	preview()
end

do
	local page, config = M.settings.pages.Appearance, M.settings.config
	local function percent(v) return math.round(v * 100) .. "%" end

	local themes = M.settings.card(page, 100, "Theme", "Color scheme for the whole app")
	local grid = M.studio.box("Frame", {Position = UDim2.fromOffset(14, 62), Size = UDim2.new(1, -28, 1, -70)}, nil, nil, themes)
	M.create("UIGridLayout", {CellSize = UDim2.new(0.25, -8, 0, 64), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid})
	local tiles = {}
	local function tile(order, name)
		local b = M.settings.make("TextButton", {LayoutOrder = order, Text = "", AutoButtonColor = false}, 10, grid)
		M.paint(b, "BackgroundColor3", "bg")
		M.settings.text(name, 9, 40, 100, b, 13)
		return b
	end
	function M.settings.redraw()
		for _, child in ipairs(grid:GetChildren()) do
			if child:IsA("GuiButton") then child:Destroy() end
		end
		table.clear(tiles)
		local add = tile(0, "Add Custom")
		M.settings.text("+", 9, 8, 100, add, 24, "muted")
		add.Activated:Connect(function() M.settings.edit() end)
		local all = table.clone(config.themes)
		for _, preset in ipairs(M.settings.presets) do table.insert(all, preset) end
		for i, data in ipairs(all) do
			local b = tile(i, data.name)
			for n, key in ipairs({"bg", "card", "accent", "text"}) do
				M.settings.make("Frame", {Position = UDim2.new((n - 1) * 0.25, n == 1 and 9 or 9 - (n - 1) * 4.5, 0, 9), Size = UDim2.new(0.25, -4, 0, 24), BackgroundColor3 = M.Themes[data.name][key]}, 3, b)
			end
			tiles[data.name] = M.create("UIStroke", {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b})
			b.Activated:Connect(function()
				config.theme = data.name
				M.settings.theme()
				M.settings.store()
			end)
			local own, index = M.settings.custom(data.name)
			if own then
				for n, entry in ipairs({{"×", function()
					table.remove(config.themes, index)
					if config.theme == own.name then config.theme = "Dark" end
					M.settings.theme()
					M.settings.store()
					M.settings.redraw()
				end}, {"✎", function() M.settings.edit(own) end}}) do
					local small = M.settings.make("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -4 - (n - 1) * 22, 0, 40), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = M.theme.line, TextColor3 = M.theme.text, Text = entry[1], TextSize = 14, Font = Enum.Font.BuilderSansBold}, 6, b)
					small.Activated:Connect(entry[2])
				end
			end
		end
		themes.Size = UDim2.new(1, -10, 0, 70 + math.ceil((#all + 1) / 4) * 72)
		M.settings.refresh()
	end
	table.insert(M.settings.refreshers, function()
		for name, outline in pairs(tiles) do
			outline.Color = M.theme[name == M.themeName and "text" or "line"]
			outline.Thickness = name == M.themeName and 2 or 1
		end
	end)

	local scale = M.settings.card(page, 66, "Window scale", "Limited by screen size")
	M.settings.slider(330, 23, 200, scale, 0.6, 1.3, function() return config.scale end, function(v) config.scale = v M.layout(0.06) end, M.settings.store, percent)

	local glass = M.settings.card(page, 66, "Panel transparency", "See the background through panels")
	M.settings.slider(330, 23, 200, glass, 0, 1, function() return config.panel end, function(v)
		config.panel = v
		M.settings.transparency()
	end, M.settings.store, percent)

	local wall = M.settings.card(page, 262, "Background", "Saved backgrounds: click to use")
	local strip = M.studio.row(18, 60, 600, 86, wall, 10)
	strip.Size = UDim2.new(1, -36, 0, 86)
	local input = M.settings.input(154, 150, "Image / video link or asset id, then Add", wall)
	local drawn = 0
	local function use(source)
		config.background = source
		M.settings.status.Text = source ~= "" and "Loading..." or ""
		M.settings.background()
		M.settings.store()
	end
	local function walls()
		drawn += 1
		for _, child in ipairs(strip:GetChildren()) do
			if child:IsA("GuiButton") then child:Destroy() end
		end
		local list = table.clone(config.walls)
		table.insert(list, 1, "")
		for i, source in ipairs(list) do
			local b = M.settings.make("TextButton", {LayoutOrder = i, Size = UDim2.fromOffset(62, 80), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, nil, strip)
			local face = M.settings.make("ImageLabel", {Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(58, 58), BackgroundColor3 = M.theme.line, ScaleType = Enum.ScaleType.Crop}, 12, b)
			local outline = M.create("UIStroke", {Color = M.theme.text, Thickness = 2, Transparency = config.background == source and 0 or 1, Parent = face})
			local name = source == "" and "None" or string.match(source, "([^/?]+)[^/]*$") or source
			M.settings.make("TextLabel", {Position = UDim2.fromOffset(0, 64), Size = UDim2.fromOffset(62, 14), BackgroundTransparency = 1, Text = name, TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.BuilderSans, TextSize = 12, TextColor3 = M.theme.muted}, nil, b)
			b.Activated:Connect(function()
				use(source)
				walls()
			end)
			if source ~= "" then
				local remove = M.settings.make("TextButton", {Position = UDim2.fromOffset(40, 4), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = M.theme.bg, TextColor3 = M.theme.text, Text = "×", TextSize = 15, Font = Enum.Font.BuilderSansBold}, 9, b)
				remove.Activated:Connect(function()
					table.remove(config.walls, table.find(config.walls, source))
					if config.background == source then use("") end
					M.settings.store()
					walls()
				end)
				local token = drawn
				task.spawn(function()
					local ok, asset, video = pcall(M.settings.resolve, source)
					if token ~= drawn or not face.Parent then return end
					if ok and not video then face.Image = asset else
						M.settings.make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = ok and "▶" or "!", TextSize = 20, Font = Enum.Font.BuilderSansBold, TextColor3 = M.theme.text}, nil, face)
					end
				end)
			else
				M.settings.make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "×", TextSize = 24, Font = Enum.Font.BuilderSans, TextColor3 = M.theme.muted}, nil, face)
			end
		end
	end
	M.settings.action("Add", 18, 154, 120, wall, true, function()
		local source = string.gsub(input.Text, "%s", "")
		if source == "" then return end
		if not table.find(config.walls, source) then table.insert(config.walls, source) end
		input.Text = ""
		use(source)
		walls()
	end)
	M.settings.text("Dim", 18, 206, 40, wall, 14, "muted")
	M.settings.slider(64, 206, 440, wall, 0, 1, function() return config.dim end, function(v)
		config.dim = v
		if M.settings.wall then M.settings.shade.BackgroundTransparency = 1 - v end
	end, M.settings.store, percent)
	M.settings.status = M.settings.text("", 18, 234, 500, wall, 13, "muted")
	M.settings.walls = walls
end

do
	local page, config = M.settings.pages.Config, M.settings.config
	local share = M.settings.card(page, 158, "Configs", "Save your look or import a friend's code")
	local box = M.settings.input(64, 130, "MNVC1:...", share)
	local status = M.settings.text("", 18, 120, 320, share, 13, "muted")
	local grid = M.studio.box("Frame", {LayoutOrder = 1000, Size = UDim2.new(1, -10, 0, 0), AutomaticSize = Enum.AutomaticSize.Y}, nil, nil, page)
	M.create("UIGridLayout", {CellSize = UDim2.new(0.5, -6, 0, 212), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid})
	local draw

	local function add(code)
		table.insert(config.presets, {name = "Config " .. (#config.presets + 1), code = code, date = os.date("%d.%m.%Y")})
		status.Text = M.settings.store() and "Saved" or "Saved until you close the script"
		draw()
	end
	M.settings.action("Import", 18, 64, 100, share, false, function()
		local code = box.Text
		if M.settings.import(code) then add(code) box.Text = "" else status.Text = "Invalid code" end
	end)
	M.settings.action("Save current", 18, 110, 140, share, true, function() add(M.settings.encode()) end)

	local function preview(preset, card)
		local ok, data = pcall(M.HttpService.JSONDecode, M.HttpService, string.match(preset.code, "MNVC1:(.+)$") or "")
		data = ok and type(data) == "table" and data or {}
		local theme = M.Themes[data.theme] or M.Themes.Dark
		if type(data.custom) == "table" and type(data.custom.colors) == "table" then
			local colors = {}
			for key, value in pairs(theme) do colors[key] = value end
			for key, hex in pairs(data.custom.colors) do
				local good, color = pcall(Color3.fromHex, hex)
				if good then colors[key] = color end
			end
			theme = colors
		end
		local function part(x, y, w, h, color, radius, parent)
			local frame = M.settings.make("Frame", {Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h), BackgroundColor3 = color}, radius, parent)
			frame:SetAttribute("MinervaSolid", true)
			return frame
		end
		local screen = M.settings.make("ImageLabel", {Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 80), BackgroundColor3 = theme.bg, ScaleType = Enum.ScaleType.Crop, ClipsDescendants = true}, 10, card)
		screen:SetAttribute("MinervaSolid", true)
		if type(data.background) == "string" and data.background ~= "" then
			task.spawn(function()
				local good, asset, video = pcall(M.settings.resolve, data.background)
				if good and not video and screen.Parent then screen.Image = asset end
			end)
		end
		local side = part(8, 8, 30, 64, theme.card, 6, screen)
		part(6, 7, 7, 7, theme.accent, 4, side)
		part(6, 22, 18, 3, theme.muted, 2, side)
		part(6, 31, 18, 3, theme.muted, 2, side)
		for i = 0, 2 do
			local row = part(46, 8 + i * 23, 0, 18, theme.card, 5, screen)
			row.Size = UDim2.new(1, -54, 0, 18)
			part(8, 7, 110 - i * 14, 4, theme.muted, 2, row)
			local pill = part(0, 5, 18, 8, i == 1 and theme.line or theme.accent, 4, row)
			pill.Position = UDim2.new(1, -24, 0, 5)
		end
		return data
	end

	function draw()
		for _, child in ipairs(grid:GetChildren()) do
			if child:IsA("Frame") then child:Destroy() end
		end
		local list = table.clone(config.presets)
		table.sort(list, function(a, b)
			if (a.fav == true) ~= (b.fav == true) then return a.fav == true end
			return table.find(config.presets, a) < table.find(config.presets, b)
		end)
		for i, preset in ipairs(list) do
			local card = M.settings.make("Frame", {LayoutOrder = i, BackgroundColor3 = M.theme.card}, 14, grid)
			M.create("UIStroke", {Color = M.theme[preset.fav and "accent" or "line"], Parent = card})
			local data = preview(preset, card)
			local function button(text, position, size, bg, fg, callback)
				local b = M.settings.make("TextButton", {Position = position, Size = size, Text = text, Font = Enum.Font.BuilderSansBold, TextSize = 14, AutoButtonColor = false, BackgroundColor3 = bg, TextColor3 = fg}, 8, card)
				M.bounce(b)
				b.Activated:Connect(function() callback(b) end)
				return b
			end
			button(preset.fav and "★" or "☆", UDim2.new(1, -42, 0, 14), UDim2.fromOffset(28, 28), M.theme.bg, M.theme.text, function()
				preset.fav = not preset.fav
				M.settings.store()
				draw()
			end).TextSize = 20
			local name = M.settings.make("TextBox", {Position = UDim2.fromOffset(14, 94), Size = UDim2.new(1, -28, 0, 22), BackgroundTransparency = 1, Text = preset.name, TextColor3 = M.theme.text, Font = Enum.Font.BuilderSansBold, TextSize = 17, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, ClipsDescendants = true}, nil, card)
			name.FocusLost:Connect(function()
				preset.name = name.Text ~= "" and string.sub(name.Text, 1, 24) or preset.name
				name.Text = preset.name
				M.settings.store()
			end)
			M.settings.make("TextLabel", {Position = UDim2.fromOffset(14, 118), Size = UDim2.new(1, -28, 0, 16), BackgroundTransparency = 1, Text = tostring(data.theme or "Dark") .. "  •  " .. (preset.date or "—") .. "  •  " .. string.format("%.1f KB", #preset.code / 1024), TextColor3 = M.theme.muted, Font = Enum.Font.BuilderSans, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, nil, card)
			button(preset.auto and "✓" or "", UDim2.fromOffset(14, 144), UDim2.fromOffset(22, 22), M.theme[preset.auto and "accent" or "line"], M.theme.bg, function()
				local state = not preset.auto
				for _, other in ipairs(config.presets) do other.auto = nil end
				preset.auto = state or nil
				M.settings.store()
				draw()
			end)
			M.settings.make("TextLabel", {Position = UDim2.fromOffset(44, 144), Size = UDim2.fromOffset(100, 22), BackgroundTransparency = 1, Text = "Auto Load", TextColor3 = M.theme.muted, Font = Enum.Font.BuilderSans, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left}, nil, card)
			button("Load", UDim2.fromOffset(14, 174), UDim2.new(0.4, -12, 0, 30), M.theme.accent, M.theme.bg, function()
				status.Text = M.settings.import(preset.code) and "Loaded " .. preset.name or "Broken config"
			end)
			button("Copy", UDim2.new(0.4, 8, 0, 174), UDim2.new(0.3, -12, 0, 30), M.theme.line, M.theme.text, function()
				local copy = setclipboard or toclipboard
				local ok = copy and pcall(copy, preset.code)
				if not ok then box.Text = preset.code end
				status.Text = ok and "Code copied" or "Copy the code from the field above"
			end)
			button("Delete", UDim2.new(0.7, 2, 0, 174), UDim2.new(0.3, -16, 0, 30), M.theme.line, Color3.fromRGB(230, 80, 80), function(b)
				if b.Text ~= "Sure?" then b.Text = "Sure?" return end
				table.remove(config.presets, table.find(config.presets, preset))
				M.settings.store()
				draw()
			end)
		end
	end
	table.insert(M.settings.refreshers, function() if page.Visible then draw() end end)
end

M.wheel = {slot = 1, kind = "Emotes", buttons = {}, token = 0}
M.wheel.gui = M.create("ScreenGui", {Name = "MinervaWheel", ResetOnSpawn = false, DisplayOrder = 1000, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = M.gui.Parent})
M.gui.Destroying:Connect(function() M.wheel.gui:Destroy() end)

function M.wheel.get(i) return M.settings.config.wheel[tostring(i)] end

function M.wheel.run(item)
	M.wheel.close()
	if not item then return end
	task.spawn(function()
		if item.ItemType == "Bundle" then
			local data = M.packs.data(item.Id)
			if data then M.packs.apply(data) end
		else
			local keep = M.emotes.selected
			M.emotes.selected = {Id = item.Id, Name = item.Name}
			M.emotes.play()
			M.emotes.selected = keep
		end
	end)
end

function M.wheel.close()
	local root = M.wheel.root
	if not root then return end
	M.wheel.root = nil
	table.clear(M.wheel.buttons)
	local scale = root:FindFirstChild("Box") and root.Box:FindFirstChildOfClass("UIScale")
	if scale then M.tween(scale, 0.15, {Scale = 0.85}) end
	task.delay(0.15, function() root:Destroy() end)
end

function M.wheel.open()
	if M.wheel.root then M.wheel.close() return end
	local theme, make = M.theme, M.settings.make
	local bar = M.settings.config.wheelStyle == "Taskbar"
	local root = make("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, nil, M.wheel.gui)
	M.wheel.root = root
	root.Activated:Connect(M.wheel.close)
	M.tween(root, 0.25, {BackgroundTransparency = bar and 1 or 0.55})
	local view = workspace.CurrentCamera.ViewportSize
	local box = make("Frame", {Name = "Box", AnchorPoint = Vector2.new(0.5, bar and 1 or 0.5), Position = bar and UDim2.new(0.5, 0, 1, 90) or UDim2.fromScale(0.5, 0.5), Size = bar and UDim2.fromOffset(610, 72) or UDim2.fromOffset(440, 440), BackgroundColor3 = theme.bg, BackgroundTransparency = bar and 0.08 or 1}, bar and 14 or nil, root)
	local fit = math.min(1, (view.X - 20) / (bar and 610 or 440), (view.Y - 20) / 440)
	local scale = M.create("UIScale", {Scale = bar and fit or fit * 0.7, Parent = box})
	if bar then
		M.create("UIStroke", {Color = theme.line, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = box})
		M.tween(box, 0.4, {Position = UDim2.new(0.5, 0, 1, -18)}, Enum.EasingStyle.Back)
	else
		M.tween(scale, 0.35, {Scale = fit}, Enum.EasingStyle.Back)
	end
	local title = make("TextLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = bar and UDim2.new(0.5, 0, 0, -24) or UDim2.fromScale(0.5, 0.5), Size = bar and UDim2.fromOffset(240, 30) or UDim2.fromOffset(140, 140), BackgroundColor3 = theme.bg, BackgroundTransparency = bar and 1 or 0, TextColor3 = theme.text, Font = Enum.Font.BuilderSansBold, TextSize = 16, TextWrapped = true, Text = bar and "" or "Stop"}, bar and 10 or 70, box)
	if not bar then
		M.create("UIStroke", {Color = theme.line, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = title})
	end
	local function hover(text)
		title.Text = text or (bar and "" or "Stop")
		if bar then title.BackgroundTransparency = text and 0 or 1 end
	end
	local stop = make("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = bar and UDim2.fromOffset(570, 36) or UDim2.fromScale(0.5, 0.5), Size = bar and UDim2.fromOffset(52, 52) or UDim2.fromOffset(140, 140), BackgroundColor3 = theme.card, BackgroundTransparency = bar and 0 or 1, Text = bar and "■" or "", TextSize = 20, TextColor3 = theme.text, Font = Enum.Font.BuilderSansBold, ZIndex = 2}, bar and 10 or 70, box)
	stop.MouseEnter:Connect(function() hover("Stop") end)
	stop.MouseLeave:Connect(function() hover() end)
	stop.Activated:Connect(function()
		M.emotes.stop()
		M.wheel.close()
	end)
	if bar then make("Frame", {Position = UDim2.fromOffset(532, 18), Size = UDim2.fromOffset(1, 36), BackgroundColor3 = theme.line}, nil, box) end
	for i = 1, 8 do
		local item = M.wheel.get(i)
		local angle = math.rad((i - 1) * 45 - 90)
		local home = bar and UDim2.fromOffset(40 + (i - 1) * 64, 36) or UDim2.new(0.5, math.cos(angle) * 160, 0.5, math.sin(angle) * 160)
		local size = bar and 56 or 92
		local b = make("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = bar and home or UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundColor3 = theme.card, Text = "", AutoButtonColor = false}, bar and 10 or size / 2, box)
		local line = M.create("UIStroke", {Color = theme.line, Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = bar and 1 or 0, Parent = b})
		local icon = make("ImageLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromScale(0.78, 0.78), BackgroundTransparency = 1, Image = item and M.studio.thumb(item) or ""}, size / 2, b)
		make("TextLabel", {Position = UDim2.fromOffset(bar and 2 or 0, bar and 1 or 70), Size = bar and UDim2.fromOffset(12, 12) or UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = tostring(i), TextColor3 = theme.muted, Font = Enum.Font.BuilderSansBold, TextSize = 12}, nil, b)
		local pill = bar and item and make("Frame", {AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, 6), Size = UDim2.fromOffset(8, 3), BackgroundColor3 = theme.accent}, 2, b)
		if not bar then task.delay(i * 0.02, function() M.tween(b, 0.4, {Position = home}, Enum.EasingStyle.Back) end) end
		local grow = M.create("UIScale", {Parent = b})
		b.MouseEnter:Connect(function()
			hover(item and item.Name or "Empty slot")
			line.Color, line.Transparency = theme.accent, 0
			M.tween(grow, 0.25, {Scale = bar and 1 or 1.16}, Enum.EasingStyle.Back)
			M.tween(icon, 0.25, {Position = UDim2.new(0.5, 0, 0.5, bar and -5 or 0)}, Enum.EasingStyle.Back)
			if pill then M.tween(pill, 0.25, {Size = UDim2.fromOffset(24, 3)}) end
		end)
		b.MouseLeave:Connect(function()
			hover()
			line.Color, line.Transparency = theme.line, bar and 1 or 0
			M.tween(grow, 0.2, {Scale = 1})
			M.tween(icon, 0.2, {Position = UDim2.fromScale(0.5, 0.5)})
			if pill then M.tween(pill, 0.2, {Size = UDim2.fromOffset(8, 3)}) end
		end)
		b.Activated:Connect(function() M.wheel.run(item) end)
	end
end

M.connect(M.UserInputService.InputBegan, function(input)
	if not M.wheel.root or M.UserInputService:GetFocusedTextBox() then return end
	local i = table.find({"One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight"}, input.KeyCode.Name)
	if i then M.wheel.run(M.wheel.get(i)) end
end)

table.insert(M.settings.actions, {"wheel", "Open emote wheel", function() M.wheel.open() end})

do
	local page, config, make = M.settings.pages.Wheel, M.settings.config, M.settings.make
	if not config.wheelBound then
		config.wheelBound = true
		config.binds.wheel = config.binds.wheel or "G"
	end

	local styles = M.settings.card(page, 140, "Style")
	for n, name in ipairs({"Radial", "Taskbar"}) do
		local tile = M.studio.box("TextButton", {Position = UDim2.fromOffset(18 + (n - 1) * 170, 48), Size = UDim2.fromOffset(160, 76), Text = "", AutoButtonColor = false}, "bg", 10, styles)
		local outline = M.create("UIStroke", {Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = tile})
		if n == 1 then
			for i = 0, 7 do
				M.studio.box("Frame", {Position = UDim2.fromOffset(75 + math.cos(i * math.pi / 4) * 25, 33 + math.sin(i * math.pi / 4) * 25), Size = UDim2.fromOffset(10, 10)}, "muted", 5, tile)
			end
		else
			local strip = M.studio.box("Frame", {Position = UDim2.fromOffset(12, 46), Size = UDim2.fromOffset(136, 22)}, "line", 6, tile)
			for i = 0, 6 do M.studio.box("Frame", {Position = UDim2.fromOffset(9 + i * 18, 5), Size = UDim2.fromOffset(12, 12)}, "text", 3, strip) end
		end
		M.settings.text(name, 9, 4, 90, tile, 13, "muted")
		M.bounce(tile)
		M.connect(tile.Activated, function()
			config.wheelStyle = name
			M.settings.store()
			M.settings.refresh()
			M.wheel.close()
			M.wheel.open()
		end)
		table.insert(M.settings.refreshers, function() outline.Color = M.theme[config.wheelStyle == name and "accent" or "line"] end)
	end

	local slots = M.settings.card(page, 372, "Slots", "Pick a slot, then an item on the right")
	local ring = M.studio.box("Frame", {Position = UDim2.fromOffset(12, 68), Size = UDim2.fromOffset(268, 268)}, nil, nil, slots)
	local center = M.settings.text("", 74, 114, 120, ring, 13, "muted")
	center.TextXAlignment, center.TextWrapped, center.Size = Enum.TextXAlignment.Center, true, UDim2.fromOffset(120, 40)
	local circles = {}
	local function paint()
		for i, c in ipairs(circles) do
			local item = M.wheel.get(i)
			c.button.BackgroundColor3 = M.theme.bg
			c.line.Color = M.theme[i == M.wheel.slot and "accent" or "line"]
			c.line.Thickness = i == M.wheel.slot and 3 or 1
			c.icon.Image = item and M.studio.thumb(item) or ""
			c.plus.Text = item and "" or "+"
			c.plus.TextColor3 = M.theme.muted
			c.remove.Visible = item ~= nil
			c.remove.BackgroundColor3, c.remove.TextColor3 = M.theme.line, M.theme.text
		end
		local item = M.wheel.get(M.wheel.slot)
		center.Text = item and item.Name or "Slot " .. M.wheel.slot
	end
	for i = 1, 8 do
		local angle = math.rad((i - 1) * 45 - 90)
		local b = make("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(134 + math.cos(angle) * 100, 134 + math.sin(angle) * 100), Size = UDim2.fromOffset(62, 62), Text = "", AutoButtonColor = false}, 31, ring)
		b:SetAttribute("MinervaSolid", true)
		circles[i] = {
			button = b,
			line = M.create("UIStroke", {ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = b}),
			icon = make("ImageLabel", {Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(48, 48), BackgroundTransparency = 1}, 24, b),
			plus = make("TextLabel", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.BuilderSans, TextSize = 24}, nil, b),
			remove = make("TextButton", {Position = UDim2.fromOffset(44, 0), Size = UDim2.fromOffset(18, 18), Text = "×", TextSize = 15, Font = Enum.Font.BuilderSansBold}, 9, b),
		}
		M.bounce(b)
		M.connect(b.Activated, function()
			M.wheel.slot = i
			paint()
		end)
		M.connect(circles[i].remove.Activated, function()
			config.wheel[tostring(i)] = nil
			M.settings.store()
			paint()
		end)
	end

	local search = M.settings.input(104, 18, "Search and press Enter", slots)
	search.Position, search.Size = UDim2.fromOffset(294, 104), UDim2.new(1, -312, 0, 34)
	local grid = M.studio.box("ScrollingFrame", {Position = UDim2.fromOffset(294, 146), Size = UDim2.new(1, -306, 0, 214), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3}, nil, nil, slots)
	M.create("UIGridLayout", {CellSize = UDim2.fromOffset(78, 96), CellPadding = UDim2.fromOffset(7, 7), Parent = grid})
	M.create("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), Parent = grid})
	local note = M.settings.text("", 294, 220, 300, slots, 13, "muted")
	local pages, busy
	local function load(more)
		if more and (busy or not pages or pages.IsFinished) then return end
		busy = true
		if not more then pages = nil end
		M.wheel.token += 1
		M.wheel.loaded = true
		local token, kind, text = M.wheel.token, M.wheel.kind, search.Text
		if not more then
			for _, child in ipairs(grid:GetChildren()) do
				if child:IsA("GuiButton") then child:Destroy() end
			end
			grid.CanvasPosition = Vector2.zero
			note.Text = "Loading..."
		end
		task.spawn(function()
			local ok, items = pcall(function()
				if more then
					pages:AdvanceToNextPageAsync()
					return pages:GetCurrentPage()
				end
				local params = CatalogSearchParams.new()
				if kind == "Emotes" then
					params.AssetTypes = M.clothing.enums({"EmoteAnimation"})
				else
					params.BundleTypes = {Enum.BundleType.Animations}
				end
				params.SearchKeyword, params.Limit = text, 30
				pages = M.AvatarEditorService:SearchCatalog(params)
				return pages:GetCurrentPage()
			end)
			if token ~= M.wheel.token or not M.gui.Parent then return end
			busy = false
			note.Text = not ok and "Catalog is unavailable, press Enter" or not more and #items == 0 and "Nothing found" or ""
			for _, item in ipairs(ok and items or {}) do
				local b = make("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = M.theme.bg}, 10, grid)
				b:SetAttribute("MinervaSolid", true)
				make("ImageLabel", {Position = UDim2.fromOffset(9, 4), Size = UDim2.fromOffset(60, 60), BackgroundTransparency = 1, Image = M.studio.thumb(item)}, nil, b)
				make("TextLabel", {Position = UDim2.fromOffset(4, 66), Size = UDim2.new(1, -8, 0, 26), BackgroundTransparency = 1, Text = item.Name, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, Font = Enum.Font.BuilderSans, TextSize = 12, TextColor3 = M.theme.text}, nil, b)
				M.bounce(b)
				b.Activated:Connect(function()
					config.wheel[tostring(M.wheel.slot)] = {Id = item.Id, Name = item.Name, ItemType = kind == "Emotes" and "Asset" or "Bundle"}
					M.settings.store()
					for step = 1, 7 do
						local nextSlot = (M.wheel.slot + step - 1) % 8 + 1
						if not M.wheel.get(nextSlot) then
							M.wheel.slot = nextSlot
							break
						end
					end
					paint()
				end)
			end
		end)
	end
	M.connect(grid:GetPropertyChangedSignal("CanvasPosition"), function()
		if grid.CanvasPosition.Y + grid.AbsoluteWindowSize.Y >= grid.AbsoluteCanvasSize.Y - 40 then load(true) end
	end)
	local segments = {}
	for n, entry in ipairs({{"Emotes", "Emotes"}, {"Packs", "Animation Packs"}}) do
		segments[entry[1]] = M.studio.button(entry[2], {Position = UDim2.fromOffset(294 + (n - 1) * 154, 64), Size = UDim2.fromOffset(148, 32)}, "bg", "text", slots, function()
			M.wheel.kind = entry[1]
			M.settings.refresh()
			load()
		end)
	end
	M.connect(search.FocusLost, function(enter) if enter then load() end end)
	table.insert(M.settings.refreshers, function()
		paint()
		for kind, b in pairs(segments) do b.TextColor3 = M.theme[kind == M.wheel.kind and "text" or "muted"] end
		if page.Visible and not M.wheel.loaded then load() end
	end)

	local test = M.settings.card(page, 66, "Try it", "Keys 1-8 pick a slot while it is open. Rebind in Binds")
	M.settings.action("Open wheel", 18, 16, 120, test, true, function() M.wheel.open() end)
end

M.settings.caps = {}
M.settings.short = {RightControl = "R Ctrl", LeftControl = "L Ctrl", RightShift = "R Shift", LeftShift = "L Shift", RightAlt = "R Alt", LeftAlt = "L Alt", Return = "Enter", CapsLock = "Caps", Zero = "0", One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9"}
for _, action in ipairs(M.settings.actions) do
	local card = M.settings.card(M.settings.pages.Binds, 70, action[2])
	local side = M.settings.make("TextButton", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -18, 0, 11), Size = UDim2.fromOffset(60, 50), Text = "", AutoButtonColor = false}, 10, card)
	M.paint(side, "BackgroundColor3", "line")
	local face = M.settings.make("TextLabel", {Position = UDim2.fromOffset(3, 2), Size = UDim2.new(1, -6, 1, -10), Font = Enum.Font.GothamBold, TextSize = 14}, 8, side)
	M.paint(face, "BackgroundColor3", "bg")
	M.paint(face, "TextColor3", "text")
	M.stroke(face, "muted")
	local function press(down)
		M.tween(face, 0.08, {Position = UDim2.fromOffset(3, down and 6 or 2)})
	end
	M.settings.caps[action[1]] = press
	M.connect(side.MouseButton1Down, function() press(true) end)
	M.connect(side.MouseButton1Up, function() press(false) end)
	M.connect(side.MouseLeave, function() press(false) end)
	M.connect(side.Activated, function()
		M.settings.binding = action[1]
		M.settings.refresh()
	end)
	table.insert(M.settings.refreshers, function()
		local key = M.settings.config.binds[action[1]]
		face.Text = M.settings.binding == action[1] and "..." or key and (M.settings.short[key] or key) or "—"
		side.Size = UDim2.fromOffset(math.max(52, #face.Text * 10 + 26), 50)
	end)
end
M.connect(M.UserInputService.InputEnded, function(input)
	for name, press in pairs(M.settings.caps) do
		if M.settings.config.binds[name] == input.KeyCode.Name then press(false) end
	end
end)
M.connect(M.UserInputService.InputBegan, function(input)
	for name, press in pairs(M.settings.caps) do
		if M.settings.config.binds[name] == input.KeyCode.Name then press(true) end
	end
end)
M.settings.card(M.settings.pages.Binds, 20).BackgroundTransparency = 1
M.settings.text("Click a key to rebind. Backspace clears it", 18, 0, 320, M.settings.pages.Binds:GetChildren()[#M.settings.pages.Binds:GetChildren()], 13, "muted")

M.settings.toggle(M.settings.pages.Misc, "Wear last outfit on start", "Puts your last outfit on when the script loads", function() return M.settings.config.autoWear end, function(v) M.settings.config.autoWear = v end)
M.settings.toggle(M.settings.pages.Misc, "Re-wear after death", "Keeps your items after death or reset", function() return M.settings.config.rewear end, function(v) M.settings.config.rewear = v end)
do
	local card = M.settings.card(M.settings.pages.Misc, 66, "Take off everything", "Back to your normal avatar")
	M.settings.action("Take off", 18, 16, 120, card, true, function() M.settings.clear() end)
end

function M.settings.sync()
	if not M.settings.open or M.minimized then M.settings.cancel() end
	M.settings.page.Visible = M.settings.open and not M.minimized
	M.frame.Visible = not M.settings.open and not M.minimized
	M.settings.button.Text = M.settings.open and "Back to Marketplace" or "Settings"
end

M.profile.menu.Size = UDim2.fromOffset(220, 156)
M.profile.discord.Position = UDim2.new(0.5, 0, 0, 130)
M.settings.button = M.studio.button("Settings", {Position = UDim2.fromOffset(10, 71), Size = UDim2.fromOffset(200, 34)}, "line", "text", M.profile.menu, function()
	M.settings.open = not M.settings.open
	M.settings.binding = nil
	M.profile.set(false)
	M.filters.set(false)
	M.settings.sync()
	if M.settings.open then M.settings.select(M.settings.tab) end
end)

M.connect(M.UserInputService.InputBegan, function(input, processed)
	if input.UserInputType ~= Enum.UserInputType.Keyboard or M.UserInputService:GetFocusedTextBox() then return end
	local key, binds = input.KeyCode.Name, M.settings.config.binds
	if M.settings.binding then
		binds[M.settings.binding] = key ~= "Backspace" and key or nil
		M.settings.binding = nil
		M.settings.store()
		M.settings.refresh()
		return
	end
	if processed then return end
	for _, action in ipairs(M.settings.actions) do
		if binds[action[1]] == key then task.spawn(action[3]) end
	end
end)

M.connect(M.UserInputService.InputChanged, function(input)
	if M.settings.drag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		M.settings.drag.move(input.Position)
	end
end)
M.connect(M.UserInputService.InputEnded, function(input)
	if M.settings.drag and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
		if M.settings.drag.release then M.settings.drag.release() end
		M.settings.drag = nil
	end
end)

for _, preset in ipairs(M.settings.presets) do M.settings.build(preset.name, preset.colors) end
for i = #M.settings.config.themes, 1, -1 do
	local theme = M.settings.config.themes[i]
	if type(theme.name) == "string" and type(theme.colors) == "table" then
		M.settings.build(theme.name, theme.colors)
	else
		table.remove(M.settings.config.themes, i)
	end
end
if M.settings.config.background ~= "" and not table.find(M.settings.config.walls, M.settings.config.background) then
	table.insert(M.settings.config.walls, M.settings.config.background)
end
M.settings.theme()
M.settings.redraw()
M.settings.walls()
M.settings.background()
M.profile.menu:SetAttribute("MinervaSolid", true)
for _, object in ipairs(M.gui:GetDescendants()) do M.settings.track(object) end
M.connect(M.gui.DescendantAdded, function(object) task.defer(M.settings.track, object) end)
for _, preset in ipairs(M.settings.config.presets) do
	if preset.auto and type(preset.code) == "string" then M.settings.import(preset.code) end
end
if M.settings.config.autoWear and M.settings.config.lastOutfit then
	task.spawn(function()
		local deadline = os.clock() + 8
		while not M.player:HasAppearanceLoaded() and os.clock() < deadline do task.wait(0.1) end
		local code = M.settings.config.lastOutfit
		local target = {code = code}
		for _, saved in ipairs(M.outfits.list) do
			if saved.code == code then target = saved end
		end
		if M.gui.Parent then M.outfits.apply(target) end
	end)
end

M.connect(M.top.InputBegan, function(input)
	if M.full or M.minimized then return end
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		M.dragInput, M.dragStart, M.startOffset = input, input.Position, M.offset
	end
end)

M.connect(M.UserInputService.InputChanged, function(input)
	if not M.dragInput or M.minimized then return end
	local mouse = M.dragInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement
	if mouse or input == M.dragInput then
		local d = input.Position - M.dragStart
		M.offset = M.clamp(M.startOffset + Vector2.new(d.X, d.Y))
		M.window.Position = UDim2.new(0.5, M.offset.X, 0.5, M.offset.Y)
	end
end)

M.connect(M.UserInputService.InputEnded, function(input)
	if input == M.dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 then M.dragInput = nil end
end)

M.connect(M.gui:GetPropertyChangedSignal("AbsoluteSize"), function() M.layout(0.2) end)

M.gui.Destroying:Connect(function()
	for _, connection in ipairs(M.connections) do connection:Disconnect() end
	table.clear(M.connections)
	table.clear(M.registry)
end)

M.v11 = {}
M.rig = {base = setmetatable({}, {__mode = "k"}), hips = setmetatable({}, {__mode = "k"}), axes = Vector3.one}
M.look = {slots = {All = "All", Head = "Head", Torso = "Torso", LeftArm = "L Arm", RightArm = "R Arm", LeftLeg = "L Leg", RightLeg = "R Leg"}, target = "All"}

function M.look.default() return {height = 1, width = 1, colors = {}} end
M.look.worn, M.look.draft = M.look.default(), M.look.default()

function M.look.changed(look)
	return look.height ~= 1 or look.width ~= 1 or next(look.colors) ~= nil
end

function M.look.encode(look)
	if not M.look.changed(look) then return "" end
	local out = {math.round(look.height * 100), math.round(look.width * 100)}
	for slot, color in pairs(look.colors) do table.insert(out, slot .. ":" .. color:ToHex()) end
	return ";" .. table.concat(out, ",")
end

function M.look.parse(code)
	local look = M.look.default()
	local h, w, rest = string.match(code, ";(%d+),(%d+)(.*)$")
	if not h then return look end
	look.height, look.width = math.clamp(h / 100, 0.7, 1.4), math.clamp(w / 100, 0.6, 1.6)
	for slot, hex in string.gmatch(rest, "(%a+):(%x%x%x%x%x%x)") do
		if M.body.slots[slot] then look.colors[slot] = Color3.fromHex(hex) end
	end
	return look
end

function M.look.paint(model, look, pieces)
	local colors = model:FindFirstChildOfClass("BodyColors")
	for slot, names in pairs(M.body.slots) do
		local color = look.colors[slot]
		if colors then
			local property = slot .. "Color3"
			local old = colors:GetAttribute(property)
			if color then
				if not old then colors:SetAttribute(property, colors[property]) end
				colors[property] = color
			elseif old then
				colors[property] = old
				colors:SetAttribute(property, nil)
			end
		end
		for _, name in ipairs(names) do
			local piece = pieces[name]
			for _, part in ipairs({model:FindFirstChild(name), piece and piece.skin}) do
				local old = part:GetAttribute("MinervaColor")
				if color then
					if not old then part:SetAttribute("MinervaColor", part.Color) end
					part.Color = color
				elseif old then
					part.Color = old
					part:SetAttribute("MinervaColor", nil)
				end
			end
		end
	end
end

function M.rig.get(part)
	local data = M.rig.base[part]
	if not data then
		data = {Size = part.Size, atts = {}}
		for _, child in ipairs(part:GetChildren()) do
			if child:IsA("Attachment") then data.atts[child.Name] = child.CFrame end
		end
		M.rig.base[part] = data
	end
	return data
end

function M.rig.depth(model)
	local frames = M.body.frames(model)
	local lower, root = model:FindFirstChild("LowerTorso"), model:FindFirstChild("HumanoidRootPart")
	local a, b = lower and lower:FindFirstChild("RootRigAttachment"), root and root:FindFirstChild("RootRigAttachment")
	if not (frames and a and b) then return nil end
	local low = math.huge
	for _, name in ipairs({"LeftFoot", "RightFoot"}) do
		local foot = model:FindFirstChild(name)
		if foot and frames[name] then low = math.min(low, frames[name].Position.Y - foot.Size.Y / 2) end
	end
	return (a.CFrame * b.CFrame:Inverse()).Position.Y - low - root.Size.Y / 2
end

function M.rig.fit(model, look, pieces)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not (humanoid and model:FindFirstChild("LowerTorso")) then return end
	humanoid.AutomaticScalingEnabled = false
	local hip = M.rig.hips[humanoid]
	if not hip then
		hip = {height = humanoid.HipHeight, depth = M.rig.depth(model)}
		M.rig.hips[humanoid] = hip
	end
	local axes = Vector3.new(look.width, look.height, look.width)
	local parts = {model:FindFirstChild("HumanoidRootPart")}
	for _, names in pairs(M.body.slots) do
		for _, name in ipairs(names) do table.insert(parts, model:FindFirstChild(name)) end
	end
	for _, part in ipairs(parts) do
		local data, piece = M.rig.get(part), pieces[part.Name]
		local atts = piece and piece.atts or data.atts
		if part.Name ~= "HumanoidRootPart" then
			if piece then
				piece.size = piece.size or piece.skin.Size
				piece.skin.Size = piece.size * axes
				piece.weld.C0 = CFrame.identity
				piece.skin.CFrame = part.CFrame
			end
			part.Size = (piece and piece.size or data.Size) * axes
		end
		for name, frame in pairs(atts) do
			local attachment = part:FindFirstChild(name)
			if attachment then attachment.CFrame = frame.Rotation + frame.Position * axes end
		end
	end
	for _, motor in ipairs(model:GetDescendants()) do
		if motor:IsA("Motor6D") and motor.Part0 and motor.Part1 then
			local name = motor.Name .. "RigAttachment"
			local a, b = motor.Part0:FindFirstChild(name), motor.Part1:FindFirstChild(name)
			if a and b then motor.C0, motor.C1 = a.CFrame, b.CFrame end
		end
	end
	local depth = M.rig.depth(model)
	if depth and hip.depth then humanoid.HipHeight = hip.height + depth - hip.depth end
	M.look.paint(model, look, pieces)
end

function M.body.refit(character)
	for _, accessory in ipairs(character:GetChildren()) do
		local handle = accessory:IsA("Accoutrement") and accessory:FindFirstChild("Handle")
		local weld = handle and handle:FindFirstChildWhichIsA("Weld")
		local part = weld and weld.Part0
		if part and part.Parent == character then
			for _, own in ipairs(handle:GetChildren()) do
				local base = own:IsA("Attachment") and part:FindFirstChild(own.Name)
				if base then
					M.body.resize(handle, M.body.factor(part, M.rig.get(part)))
					weld.C0, weld.C1 = base.CFrame, own.CFrame
					break
				end
			end
		end
	end
end

function M.body.reflow(character)
	M.rig.fit(character, M.look.worn, M.body.pieces)
	M.body.refit(character)
end

function M.packs.merged(item)
	local out = {}
	for _, pack in ipairs(item.packs or {item}) do
		for folder, animations in pairs(M.packs.data(pack.Id) or {}) do
			if not pack.parts or table.find(pack.parts, folder == "swimidle" and "swim" or folder) then out[folder] = animations end
		end
	end
	return next(out) and out
end

function M.v11.choose(parent, title, names, labels, current, done)
	local chosen = {}
	for _, name in ipairs(names) do chosen[name] = not current or table.find(current, name) ~= nil end
	local shade = M.create("TextButton", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(), BackgroundTransparency = 0.45, Text = "", AutoButtonColor = false, ZIndex = 8, Parent = parent}, {M.corner(16)})
	local rows = math.ceil(#names / 2)
	local box = M.create("TextButton", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(340, 100 + rows * 40), BackgroundColor3 = M.theme.bg, Text = "", AutoButtonColor = false, Parent = shade}, {M.corner(14)})
	M.create("TextLabel", {Position = UDim2.fromOffset(16, 12), Size = UDim2.new(1, -32, 0, 22), BackgroundTransparency = 1, Text = title, Font = Enum.Font.BuilderSansBold, TextSize = 18, TextColor3 = M.theme.text, Parent = box})
	local buttons = {}
	local function button(text, x, y, w, callback)
		local b = M.create("TextButton", {Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, 32), Text = text, Font = Enum.Font.BuilderSansBold, TextSize = 14, AutoButtonColor = false, BackgroundColor3 = M.theme.card, TextColor3 = M.theme.text, Parent = box}, {M.corner(8)})
		b.Activated:Connect(callback)
		return b
	end
	local function paint()
		for name, b in pairs(buttons) do
			b.BackgroundColor3 = chosen[name] and M.theme.accent or M.theme.card
			b.TextColor3 = chosen[name] and M.theme.bg or M.theme.text
		end
	end
	for i, name in ipairs(names) do
		buttons[name] = button(labels[name] or name, 16 + (i - 1) % 2 * 158, 46 + math.floor((i - 1) / 2) * 40, 150, function()
			chosen[name] = not chosen[name]
			paint()
		end)
	end
	paint()
	local y = 54 + rows * 40
	button("Cancel", 16, y, 80, function() shade:Destroy() end)
	button("All / None", 102, y, 96, function()
		local state = false
		for _, name in ipairs(names) do state = state or not chosen[name] end
		for _, name in ipairs(names) do chosen[name] = state end
		paint()
	end)
	button("Apply", 204, y, 120, function()
		local list = {}
		for _, name in ipairs(names) do
			if chosen[name] then table.insert(list, name) end
		end
		shade:Destroy()
		done(list)
	end)
end

M.v11.parts = {Head = "Head", Torso = "Torso", LeftArm = "Left arm", RightArm = "Right arm", LeftLeg = "Left leg", RightLeg = "Right leg"}
M.v11.anims = {idle = "Idle", walk = "Walk", run = "Run", jump = "Jump", fall = "Fall", climb = "Climb", swim = "Swim"}

function M.v11.kind(item)
	if item.kind == "Body" and item.sub == "Full bodies" then return M.body.order, M.v11.parts, "body parts" end
	if item.ItemType == "Bundle" and (item.kind == "Emotes" or not item.kind) then return M.packs.order, M.v11.anims, "animations" end
end

M.v11.pick = M.emotes.button("Choose: All", 0, -122, 1, function()
	local item = M.emotes.selected
	local names, labels, title = M.v11.kind(item)
	M.v11.choose(M.window, "Choose " .. title, names, labels, M.emotes.only, function(list)
		if M.emotes.selected ~= item or #list == 0 then return end
		M.v11.set(list)
	end)
end)
M.v11.pick.Visible = false

function M.v11.set(list)
	local names, labels = M.v11.kind(M.emotes.selected)
	M.emotes.only = #list < #names and list or nil
	local shown = {}
	for _, name in ipairs(list) do table.insert(shown, labels[name]) end
	M.v11.pick.Text = "Choose: " .. (M.emotes.only and table.concat(shown, ", ") or "All")
	M.v11.pick.TextTruncate = Enum.TextTruncate.AtEnd
end

M.v11.preview = M.emotes.preview
function M.emotes.preview(item)
	M.emotes.only, M.v11.pick.Text = nil, "Choose: All"
	M.v11.preview(item)
	local show = M.v11.kind(item) ~= nil
	M.v11.pick.Visible = show
	M.emotes.name.Position = UDim2.new(0, 10, 1, show and -166 or -130)
	M.emotes.info.Position = UDim2.new(0, 10, 1, show and -146 or -110)
	if show then M.emotes.view.Size -= UDim2.fromOffset(0, 36) end
end

function M.studio.picker(item)
	local names, labels, title = M.v11.kind(item)
	local _, current = M.studio.find(item.Id)
	M.v11.choose(M.studio.frame, "Choose " .. title, names, labels, current and current.item.parts, function(list)
		if M.studio.busy then return end
		local index = M.studio.find(item.Id)
		if index then table.remove(M.studio.items, index) end
		if #list > 0 then
			local copy = table.clone(item)
			copy.parts = #list < #names and list or nil
			if M.studio.add(copy) then M.studio.remember("Recent", copy) end
		end
		M.studio.wearing()
		M.studio.render()
	end)
end

M.studio.button("Wear", {Position = UDim2.fromOffset(394, 10), Size = UDim2.fromOffset(88, 30)}, "accent", "bg", M.studio.frame, function()
	if M.outfits.busy or M.studio.busy then return end
	M.studio.status.Text = "Applying..."
	task.spawn(function()
		if #M.studio.items == 0 then
			M.outfits.takeOff()
			M.look.worn = M.look.parse(M.look.encode(M.look.draft))
			M.body.reflow(M.player.Character)
			M.studio.status.Text = M.look.changed(M.look.worn) and "Applied (only you can see it)" or "Back to your avatar"
			return
		end
		M.outfits.apply({code = M.outfits.encode()})
		M.studio.status.Text = M.outfits.status.Text
	end)
end)

M.v11.panel = M.studio.box("TextButton", {Position = UDim2.fromOffset(332, 52), Size = UDim2.fromOffset(532, 474), Text = "", AutoButtonColor = false, Visible = false, ZIndex = 5}, "bg", 12, M.studio.frame)
M.v11.close, M.v11.open = M.settings.hsv(M.v11.panel)

function M.v11.paint(color)
	local look, target = M.look.draft, M.look.target
	if target == "All" then
		for slot in pairs(M.body.slots) do look.colors[slot] = color end
	else
		look.colors[target] = color
	end
	if M.v11.queued then return end
	M.v11.queued = true
	task.delay(0.15, function()
		M.v11.queued = false
		M.studio.render()
	end)
end

do
	local panel, chips = M.v11.panel, {}
	M.settings.text("Skin color", 16, 10, 200, panel, 17)
	for i, slot in ipairs({"All", "Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg"}) do
		chips[slot] = M.studio.button(M.look.slots[slot], {Position = UDim2.fromOffset(16 + (i - 1) * 72, 40), Size = UDim2.fromOffset(68, 30)}, "card", "muted", panel, function()
			M.look.target = slot
			for name, chip in pairs(chips) do chip.TextColor3 = name == slot and M.theme.text or M.theme.muted end
		end)
	end
	chips.All.TextColor3 = M.theme.text
	for i, hex in ipairs({"ffe0c4", "f1c9a5", "eab892", "d7a579", "c68642", "a0663c", "7c4a2d", "4f2f1d", "f5cd30", "ffffff", "a3a2a5", "1b1b1b", "c4281c", "da8541", "4b974b", "0d69ac", "6b327c", "ff66cc", "00d4d4", "b4d2e4"}) do
		local color = Color3.fromHex(hex)
		local swatch = M.create("TextButton", {Position = UDim2.fromOffset(16 + (i - 1) % 10 * 50, 82 + math.floor((i - 1) / 10) * 50), Size = UDim2.fromOffset(42, 42), BackgroundColor3 = color, Text = "", Parent = panel}, {M.corner(10)})
		M.stroke(swatch, "line")
		M.connect(swatch.Activated, function() M.v11.paint(color) end)
	end
	M.studio.button("Palette", {Position = UDim2.fromOffset(16, 188), Size = UDim2.fromOffset(120, 32)}, "accent", "bg", panel, function()
		M.v11.open(M.look.draft.colors[M.look.target] or Color3.fromRGB(234, 184, 146), M.v11.paint)
	end)
	M.studio.button("Default color", {Position = UDim2.fromOffset(146, 188), Size = UDim2.fromOffset(140, 32)}, "card", "text", panel, function() M.v11.paint(nil) end)
	local function percent(v) return math.round(v * 100) .. "%" end
	for i, entry in ipairs({{"Height", "height", 0.7, 1.4}, {"Width", "width", 0.6, 1.6}}) do
		local y = 390 + (i - 1) * 40
		M.settings.text(entry[1], 16, y, 60, panel, 15)
		M.settings.slider(84, y, 340, panel, entry[3], entry[4], function() return M.look.draft[entry[2]] end, function(v) M.look.draft[entry[2]] = v end, M.studio.render, percent)
	end
end

M.studio.button("Body", {Position = UDim2.fromOffset(298, 10), Size = UDim2.fromOffset(88, 30)}, "card", "text", M.studio.frame, function()
	M.v11.close()
	M.v11.panel.Visible = not M.v11.panel.Visible
	M.settings.refresh()
end)

M.v11.takeOff = M.outfits.takeOff
function M.outfits.takeOff()
	M.look.worn = M.look.default()
	M.v11.takeOff()
end

M.connect(M.player.CharacterAdded, function(character)
	if not M.settings.config.rewear then M.look.worn = M.look.default() end
	if not M.look.changed(M.look.worn) or not character:WaitForChild("Humanoid", 10) then return end
	task.wait(3)
	if character == M.player.Character and M.gui.Parent then M.body.reflow(character) end
end)

M.id = {cache = {}, parts = {[17] = "Head", [79] = "Head", [27] = "Torso", [28] = "RightArm", [29] = "LeftArm", [30] = "LeftLeg", [31] = "RightLeg"}, types = {[41] = {"Body", "Hair"}, [17] = {"Body", "Heads"}, [79] = {"Body", "Heads"}, [61] = {"Emotes"}}}
for kind, list in pairs({Clothing = {2, 11, 12, 64, 65, 66, 67, 68, 69, 70, 71, 72}, Accessories = {8, 19, 42, 43, 44, 45, 46, 47}, Makeup = {76, 77, 88, 89, 90}}) do
	for _, t in ipairs(list) do M.id.types[t] = {kind} end
end
for _, t in ipairs({27, 28, 29, 30, 31}) do M.id.types[t] = {"Body", "Full bodies"} end

function M.id.info(id)
	if not M.id.cache[id] then
		local ok, info = pcall(M.MarketplaceService.GetProductInfo, M.MarketplaceService, id)
		if ok then M.id.cache[id] = info end
	end
	return M.id.cache[id]
end

function M.id.lookup(text)
	local id = tonumber(string.match(text, "^%s*(%d%d%d%d%d+)%s*$") or string.match(text, "roblox%.com/.-(%d%d%d+)"))
	if not id then return nil end
	if not string.find(text, "bundles", 1, true) then
		local info = M.id.info(id)
		local entry = info and M.id.types[info.AssetTypeId]
		if entry then
			local field = entry[2] == "Full bodies" and M.id.parts[info.AssetTypeId] or nil
			return {{Id = id, Name = info.Name, ItemType = "Asset", kind = entry[1], sub = entry[2], field = field, parts = field and {field}, CreatorName = info.Creator and info.Creator.Name}}
		end
	end
	local ok, details = pcall(M.AssetService.GetBundleDetailsAsync, M.AssetService, id)
	if not ok then return {} end
	local t = tostring(details.BundleType)
	local kind, sub = "Body", "Full bodies"
	if string.find(t, "Anim") then
		kind, sub = "Emotes", nil
	elseif string.find(t, "Shoes") then
		kind, sub = "Clothing", nil
	elseif string.find(t, "Head") and not string.find(t, "Avatar") then
		sub = "Heads"
	end
	return {{Id = id, Name = details.Name, ItemType = "Bundle", kind = kind, sub = sub}}
end

M.copy = {token = 0}
M.copy.frame = M.studio.box("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(880, 540), Active = true, Visible = false}, "bg", 16, M.gui)
M.stroke(M.copy.frame, "line")
M.copy.scale = M.create("UIScale", {Parent = M.copy.frame})
M.label({Text = "Copy avatar", Font = Enum.Font.BuilderSansBold, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(18, 10), Size = UDim2.fromOffset(200, 30), Parent = M.copy.frame}, "text")
M.copy.status = M.label({Text = "", TextSize = 14, Position = UDim2.fromOffset(200, 10), Size = UDim2.fromOffset(460, 30), Parent = M.copy.frame}, "muted")

local function list(position, size, layout, props)
	local frame = M.studio.box("ScrollingFrame", {Position = position, Size = size, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3}, nil, nil, M.copy.frame)
	M.create(layout, props).Parent = frame
	M.create("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), Parent = frame})
	return frame
end

M.copy.grid = list(UDim2.fromOffset(16, 52), UDim2.fromOffset(848, 472), "UIGridLayout", {CellSize = UDim2.fromOffset(160, 230), CellPadding = UDim2.fromOffset(9, 9)})
M.copy.menu = M.create("Frame", {Position = UDim2.fromOffset(332, 52), Size = UDim2.fromOffset(532, 472), BackgroundTransparency = 1, Parent = M.copy.frame})
M.copy.stage = M.studio.box("Frame", {Position = UDim2.fromOffset(16, 52), Size = UDim2.fromOffset(300, 472)}, "card", 14, M.copy.frame)

function M.copy.view(parent, target, position, size)
	local view = M.create("ViewportFrame", {Position = position, Size = size, BackgroundTransparency = 1, Ambient = Color3.fromRGB(190, 190, 190), Parent = parent})
	local character = target.Character
	if not character then return end
	local old = character.Archivable
	character.Archivable = true
	local model = character:Clone()
	character.Archivable = old
	if not model then return end
	for _, object in ipairs(model:GetDescendants()) do
		if object:IsA("LuaSourceContainer") or object:IsA("Sound") or object:IsA("Tool") or object:IsA("BillboardGui") or object:IsA("ForceField") then object:Destroy() end
	end
	local root = model:FindFirstChild("HumanoidRootPart")
	if not root then model:Destroy() return end
	root.Anchored = true
	model:PivotTo(CFrame.new())
	M.create("WorldModel", {Parent = view}, {model})
	local camera = M.create("Camera", {FieldOfView = 40, CFrame = CFrame.lookAt(Vector3.new(0, 0.3, -9.5), Vector3.zero), Parent = view})
	view.CurrentCamera = camera
end

function M.copy.clear()
	M.copy.token += 1
	for _, holder in ipairs({M.copy.grid, M.copy.menu, M.copy.stage}) do
		for _, child in ipairs(holder:GetChildren()) do
			if child:IsA("GuiObject") then child:Destroy() end
		end
	end
	M.copy.status.Text = ""
end

function M.copy.players()
	M.copy.clear()
	M.copy.target = nil
	M.copy.grid.Visible, M.copy.menu.Visible, M.copy.stage.Visible = true, false, false
	local token = M.copy.token
	local others = M.Players:GetPlayers()
	table.remove(others, table.find(others, M.player))
	if #others == 0 then M.copy.status.Text = "No other players on this server" end
	task.spawn(function()
		for _, target in ipairs(others) do
			if token ~= M.copy.token then return end
			local card = M.create("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = M.theme.card, Parent = M.copy.grid}, {M.corner(12)})
			for i, data in ipairs({{target.DisplayName, "text", 15}, {"@" .. target.Name, "muted", 13}}) do
				M.create("TextLabel", {Position = UDim2.fromOffset(8, 8 + (i - 1) * 18), Size = UDim2.new(1, -16, 0, 18), BackgroundTransparency = 1, Text = data[1], Font = Enum.Font.BuilderSansBold, TextSize = data[3], TextColor3 = M.theme[data[2]], TextTruncate = Enum.TextTruncate.AtEnd, Parent = card})
			end
			M.copy.view(card, target, UDim2.fromOffset(0, 44), UDim2.new(1, 0, 1, -48))
			M.bounce(card)
			card.Activated:Connect(function() M.copy.select(target) end)
			task.wait()
		end
	end)
end

M.skin = {busy = false}
do
	local S, MARK = M.skin, "MinervaSkin"
	local CLOTHES = {Shirt = true, Pants = true, ShirtGraphic = true}
	local SCALES = {"BodyTypeScale", "DepthScale", "HeadScale", "HeightScale", "ProportionScale", "WidthScale"}
	local FIELDS = {"Head", "Torso", "LeftArm", "RightArm", "LeftLeg", "RightLeg", table.unpack(SCALES)}
	local PARTS, RIG = {"LowerTorso"}, {LowerTorso = "RootRigAttachment"}
	for _, link in ipairs(M.body.tree) do
		table.insert(PARTS, link[1])
		RIG[link[1]] = link[3]
	end
	local backup, overlay, persist
	S.scales = SCALES

	local function dup(object)
		if not object then return nil end
		local old = object.Archivable
		object.Archivable = true
		local ok, copy = pcall(object.Clone, object)
		object.Archivable = old
		return ok and copy or nil
	end

	local function junk(object)
		return object:IsA("JointInstance") or object:IsA("WeldConstraint") or object:IsA("Constraint") or object:IsA("BodyMover") or object:IsA("Humanoid") or object:IsA("BaseScript")
	end

	local function clean(object)
		if not object then return nil end
		for _, child in ipairs(object:GetDescendants()) do
			if child:IsA("BasePart") then
				child.Anchored, child.CanCollide, child.CanTouch, child.CanQuery, child.Massless = false, false, false, false, true
			elseif junk(child) then
				child:Destroy()
			end
		end
		return object
	end

	local function mine()
		local char = M.player.Character
		return char, char and char:FindFirstChildOfClass("Humanoid")
	end

	local function weld(part0, c0, handle, c1)
		handle.CFrame = part0.CFrame * c0 * c1:Inverse()
		M.create("Weld", {Name = "AccessoryWeld", Part0 = part0, Part1 = handle, C0 = c0, C1 = c1, Parent = handle})
	end

	local function seat(accessory, char)
		local handle = accessory:FindFirstChild("Handle")
		if not (handle and handle:IsA("BasePart")) then return end
		local old = handle:FindFirstChild("AccessoryWeld")
		if old and old:IsA("JointInstance") and old.Part0 and old.Part1 and old.Part0:IsDescendantOf(char) and old.Part1:IsDescendantOf(char) then return end
		if old then old:Destroy() end
		local targets = {}
		for _, object in ipairs(char:GetDescendants()) do
			if object:IsA("Attachment") and not targets[object.Name] and object.Parent:IsA("BasePart") and not object:IsDescendantOf(accessory) and not object.Parent:FindFirstAncestorOfClass("Accessory") then
				targets[object.Name] = object
			end
		end
		for _, own in ipairs(handle:GetChildren()) do
			local target = own:IsA("Attachment") and targets[own.Name]
			if target then return weld(target.Parent, target.CFrame, handle, own.CFrame) end
		end
		if handle:FindFirstChildWhichIsA("WrapLayer") then return end
		local head = char:FindFirstChild("Head")
		if head then weld(head, CFrame.new(0, head.Size.Y / 2, 0), handle, accessory.AttachmentPoint) end
	end

	local function give(char, hum, source)
		local clone = clean(dup(source))
		if not clone then return false end
		clone:SetAttribute(MARK, true)
		local head, handle = char:FindFirstChild("Head"), clone:FindFirstChild("Handle")
		if head and handle and handle:IsA("BasePart") then handle.CFrame = head.CFrame end
		if not pcall(hum.AddAccessory, hum, clone) then
			clone:Destroy()
			return false
		end
		task.defer(function()
			if clone.Parent == char then seat(clone, char) end
		end)
		return true
	end

	local function collect(source, test)
		local list = {}
		for _, child in ipairs(source:GetChildren()) do
			if test(child) then
				local copy = clean(dup(child))
				if copy then table.insert(list, copy) end
			end
		end
		return list
	end

	local function isClothing(object) return CLOTHES[object.ClassName] == true end
	local function isAccessory(object) return object:IsA("Accessory") end

	local function snapshot()
		local char = M.player.Character
		if backup or not char then return end
		local head = char:FindFirstChild("Head")
		local face = head and head:FindFirstChildOfClass("Decal")
		backup = {char = char, face = face and face.Texture, items = collect(char, function(c) return isClothing(c) or isAccessory(c) or c:IsA("BodyColors") end)}
	end

	local function describe(player, hum)
		if hum then
			local ok, applied = pcall(hum.GetAppliedDescription, hum)
			if ok and applied then return applied end
		end
		local ok, fetched = pcall(M.Players.GetHumanoidDescriptionFromUserId, M.Players, player.UserId)
		return ok and fetched or nil
	end

	function S.read(player)
		return describe(player, player.Character and player.Character:FindFirstChildOfClass("Humanoid"))
	end

	local function signature(char)
		local out = {}
		for _, name in ipairs(PARTS) do
			local part = char:FindFirstChild(name)
			if part then table.insert(out, name .. (part:IsA("MeshPart") and part.MeshId or "") .. tostring(part.Size)) end
		end
		return table.concat(out, "|")
	end

	local function frames(model)
		if not model:FindFirstChild("LowerTorso") then return nil end
		local out = {LowerTorso = CFrame.identity}
		for _, link in ipairs(M.body.tree) do
			local parent, child = model:FindFirstChild(link[2]), model:FindFirstChild(link[1])
			local a, b = parent and parent:FindFirstChild(link[3]), child and child:FindFirstChild(link[3])
			if out[link[2]] and a and b then out[link[1]] = out[link[2]] * a.CFrame * b.CFrame:Inverse() end
		end
		return out
	end

	local function modelFrom(hum, description)
		local ok, model = pcall(M.Players.CreateHumanoidModelFromDescription, M.Players, description, hum.RigType)
		return ok and model or nil
	end

	local function clearOverlay()
		local current = overlay
		overlay = nil
		if not current then return end
		for _, entry in ipairs(current.hidden) do
			if entry[1].Parent then entry[1].Transparency = entry[2] end
		end
		if current.hum.Parent then pcall(function() current.hum.HipHeight = current.hip end) end
		current.folder:Destroy()
	end

	local function quiet(char, limit)
		local deadline, last, since = os.clock() + limit, -1, os.clock()
		while os.clock() < deadline and M.player.Character == char do
			local count = 0
			for _, child in ipairs(char:GetChildren()) do
				if isClothing(child) or isAccessory(child) then count += 1 end
			end
			if count ~= last then
				last, since = count, os.clock()
			elseif os.clock() - since >= 0.4 then
				return
			end
			task.wait(0.1)
		end
	end

	local function mesh(part) return string.match(part.MeshId, "%d+") or part.MeshId end

	local function matches(char, model)
		for _, name in ipairs(PARTS) do
			local a, b = char:FindFirstChild(name), model:FindFirstChild(name)
			if a and b and a:IsA("MeshPart") and b:IsA("MeshPart") then
				if mesh(a) ~= mesh(b) or (a.Size - b.Size).Magnitude > 0.05 * math.max(b.Size.Magnitude, 1) then return false end
				local x, y = a:FindFirstChild(RIG[name]), b:FindFirstChild(RIG[name])
				if x and y and (x.Position - y.Position).Magnitude > 0.05 then return false end
			end
		end
		return true
	end

	local function landed(char, model, before)
		local started = os.clock()
		while M.player.Character == char do
			if matches(char, model) then return true end
			local elapsed = os.clock() - started
			if elapsed > 3 or (elapsed > 0.9 and signature(char) == before) then return false end
			task.wait(0.1)
		end
		return false
	end

	local function sync(char)
		local model = overlay and overlay.folder
		if not (model and model.Parent) then return end
		for _, class in ipairs(M.body.sync) do
			local old = model:FindFirstChildOfClass(class)
			if old then old:Destroy() end
			local copy = dup(char:FindFirstChildOfClass(class))
			if copy then copy.Parent = model end
		end
		local head, skin = char:FindFirstChild("Head"), model:FindFirstChild("Head")
		local face = head and head:FindFirstChildOfClass("Decal")
		local other = skin and skin:FindFirstChildOfClass("Decal")
		if face and other then other.Texture = face.Texture end
	end

	local function build(char, hum, description)
		if hum.RigType ~= Enum.HumanoidRigType.R15 then return false end
		local model = modelFrom(hum, description)
		if not model then return false end
		if M.player.Character ~= char then model:Destroy() return false end
		clearOverlay()
		local before, after = frames(char), frames(model)
		local anchor = CFrame.identity
		local lowerOld, lowerNew = char:FindFirstChild("LowerTorso"), model:FindFirstChild("LowerTorso")
		local a = lowerOld and lowerOld:FindFirstChild("RootRigAttachment")
		local b = lowerNew and lowerNew:FindFirstChild("RootRigAttachment")
		if a and b then anchor = a.CFrame * b.CFrame:Inverse() end
		local offsets = {}
		for _, name in ipairs(PARTS) do
			local skin, old = model:FindFirstChild(name), char:FindFirstChild(name)
			if skin and old then
				if before and after and before[name] and after[name] then
					offsets[name] = before[name]:Inverse() * anchor * after[name]
				else
					local x, y = old:FindFirstChild(RIG[name]), skin:FindFirstChild(RIG[name])
					offsets[name] = x and y and x.CFrame * y.CFrame:Inverse() or CFrame.identity
				end
			end
		end
		for _, object in ipairs(model:GetDescendants()) do
			if object:IsA("JointInstance") or object:IsA("LuaSourceContainer") or object:IsA("Attachment") or object:IsA("FaceControls") then object:Destroy() end
		end
		local modelHum = model:FindFirstChildOfClass("Humanoid")
		local hip = modelHum and modelHum.HipHeight
		local hidden, kept = {}, {}
		local function hide(object)
			table.insert(hidden, {object, object.Transparency == 1 and 0 or object.Transparency})
			object.Transparency = 1
		end
		for name, offset in pairs(offsets) do
			local skin, old = model:FindFirstChild(name), char:FindFirstChild(name)
			skin.Anchored, skin.CanCollide, skin.CanQuery, skin.CanTouch, skin.Massless = false, false, false, false, true
			skin.CFrame = old.CFrame * offset
			M.create("Weld", {Name = "SkinWeld", Part0 = old, Part1 = skin, C0 = offset, Parent = skin})
			kept[skin] = true
			hide(old)
			for _, child in ipairs(old:GetChildren()) do
				if child:IsA("Decal") or child:IsA("Texture") then hide(child) end
			end
		end
		if not next(kept) then model:Destroy() return false end
		for _, child in ipairs(model:GetChildren()) do
			if child ~= modelHum and not kept[child] then child:Destroy() end
		end
		if modelHum then
			modelHum:ClearAllChildren()
			for property, value in pairs({EvaluateStateMachine = false, BreakJointsOnDeath = false, RequiresNeck = false, DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None, HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff}) do
				pcall(function() modelHum[property] = value end)
			end
		end
		model.Name = "MinervaSkinBody"
		overlay = {folder = model, hidden = hidden, hum = hum, hip = hum.HipHeight}
		if hip and hip > 0 then pcall(function() hum.HipHeight = hip end) end
		model.Parent = char
		sync(char)
		return true
	end

	local function applyBody(char, hum, body)
		local description = describe(M.player, hum)
		if not description then return false, false end
		if backup and backup.char == char and not backup.description then backup.description = dup(description) end
		clearOverlay()
		local differs = false
		for field, value in pairs(body) do
			if description[field] ~= value then differs = true break end
		end
		if not differs then return true, false end
		local base = dup(description)
		for field, value in pairs(body) do
			pcall(function() description[field] = value end)
		end
		local reference = modelFrom(hum, description)
		local before = signature(char)
		local ok = pcall(hum.ApplyDescription, hum, description)
		local done = false
		if ok and M.player.Character == char then
			if reference then
				done = landed(char, reference, before)
			else
				task.wait(0.4)
				done = signature(char) ~= before
			end
		end
		if reference then reference:Destroy() end
		if M.player.Character ~= char then return false, false end
		if done then
			quiet(char, 2.5)
			return true, true
		end
		local rebuilt = false
		if ok and base and signature(char) ~= before then
			pcall(hum.ApplyDescription, hum, base)
			quiet(char, 2.5)
			rebuilt = true
			if M.player.Character ~= char then return false, false end
		end
		if base then
			for _, field in ipairs(SCALES) do description[field] = base[field] end
		end
		return build(char, hum, description), rebuilt
	end

	local function apply(char, hum, record, parts)
		local all, success = parts == nil, true
		if (all or parts.Body) and record.Body then
			local applied, rebuilt = applyBody(char, hum, record.Body)
			if applied and rebuilt then all = true end
			success = applied
		end
		if M.player.Character ~= char then return false end
		local function wants(key) return record[key] ~= nil and (all or parts[key] == true) end
		if wants("Clothing") then
			for _, child in ipairs(char:GetChildren()) do
				if isClothing(child) then child:Destroy() end
			end
			for _, item in ipairs(record.Clothing) do
				local copy = dup(item)
				if copy then
					copy:SetAttribute(MARK, true)
					copy.Parent = char
				end
			end
		end
		if wants("Colors") then
			local copy = dup(record.Colors)
			if copy then
				local old = char:FindFirstChildOfClass("BodyColors")
				if old then old:Destroy() end
				copy:SetAttribute(MARK, true)
				copy.Parent = char
			end
		end
		if wants("Face") then
			local head = char:FindFirstChild("Head")
			local decal = head and head:FindFirstChildOfClass("Decal")
			if decal then decal.Texture = record.Face end
		end
		if wants("Accessories") then
			for _, child in ipairs(char:GetChildren()) do
				if isAccessory(child) then child:Destroy() end
			end
			for _, item in ipairs(record.Accessories) do give(char, hum, item) end
		end
		if wants("Pack") then
			local applied = M.copy.pack(record.Pack)
			success = success and applied
		end
		sync(char)
		return success
	end

	local function missing(char, record)
		local function has(test)
			for _, child in ipairs(char:GetChildren()) do
				if child:GetAttribute(MARK) and test(child) then return true end
			end
			return false
		end
		return record.Clothing and #record.Clothing > 0 and not has(isClothing)
			or record.Accessories and #record.Accessories > 0 and not has(isAccessory)
			or record.Colors and not has(function(c) return c:IsA("BodyColors") end)
	end

	local function verify(char, hum, record)
		for _, delay in ipairs({1.2, 1.5}) do
			task.wait(delay)
			if persist ~= record or M.player.Character ~= char or not M.gui.Parent then return end
			if not S.busy and missing(char, record) then
				local parts = {}
				for key in pairs(record) do
					if key ~= "Body" then parts[key] = true end
				end
				S.busy = true
				pcall(apply, char, hum, record, parts)
				S.busy = false
			end
		end
	end

	function S.run(fill)
		if S.busy then return false end
		if not backup then
			M.settings.clear()
			task.wait(0.3)
		end
		local char, hum = mine()
		if not hum then return false end
		S.busy = true
		local ok, result = pcall(function()
			snapshot()
			local record, used = persist or {}, {}
			if fill(record, used, char, hum) == false then return false end
			persist = record
			return apply(char, hum, record, used)
		end)
		S.busy = false
		if not ok then warn("[Minerva] copy failed: " .. tostring(result)) return false end
		if persist then task.spawn(verify, char, hum, persist) end
		return result
	end

	function S.take(record, used, source, key)
		if key == "Clothing" then
			record.Clothing = collect(source, isClothing)
		elseif key == "Accessories" then
			record.Accessories = collect(source, isAccessory)
		elseif key == "Colors" then
			record.Colors = dup(source:FindFirstChildOfClass("BodyColors"))
			if not record.Colors then return false end
		elseif key == "Face" then
			local head = source:FindFirstChild("Head")
			local decal = head and head:FindFirstChildOfClass("Decal")
			if not decal then return false end
			record.Face = decal.Texture
		end
		used[key] = true
		return true
	end

	function S.fields(record, used, description, fields)
		record.Body = record.Body or {}
		for _, field in ipairs(fields) do record.Body[field] = description[field] end
		used.Body = true
	end

	S.all = FIELDS

	function S.piece(source)
		return S.run(function(record, used, char, hum)
			if not source.Parent then return false end
			if source:IsA("Accessory") then
				if not give(char, hum, source) then return false end
				record.Accessories = collect(char, isAccessory)
			else
				local copy = clean(dup(source))
				if not copy then return false end
				record.Clothing = collect(char, function(c) return isClothing(c) and c.ClassName ~= source.ClassName end)
				table.insert(record.Clothing, copy)
				used.Clothing = true
			end
		end)
	end

	function S.restore()
		local saved = backup
		local char, hum = mine()
		backup, persist = nil, nil
		clearOverlay()
		if not (saved and saved.char == char and hum) then return end
		if saved.description then
			pcall(hum.ApplyDescription, hum, saved.description)
			task.wait(0.25)
		end
		if M.player.Character ~= char then return end
		for _, child in ipairs(char:GetChildren()) do
			if isClothing(child) or isAccessory(child) or child:IsA("BodyColors") then child:Destroy() end
		end
		for _, item in ipairs(saved.items) do
			if item:IsA("Accessory") then
				give(char, hum, item)
			else
				item.Parent = char
			end
		end
		local head = char:FindFirstChild("Head")
		local face = head and head:FindFirstChildOfClass("Decal")
		if face and saved.face then face.Texture = saved.face end
	end

	M.connect(M.player.CharacterAdded, function(char)
		overlay, backup = nil, nil
		if not M.settings.config.rewear then persist = nil end
		local record = persist
		if not record then return end
		local hum = char:WaitForChild("Humanoid", 10)
		if not (hum and char:WaitForChild("Head", 10)) then return end
		local deadline = os.clock() + 8
		while not M.player:HasAppearanceLoaded() and os.clock() < deadline do task.wait(0.1) end
		task.wait(0.35)
		local function alive() return persist == record and M.player.Character == char and M.gui.Parent ~= nil end
		if not alive() then return end
		S.busy = true
		snapshot()
		pcall(apply, char, hum, record, nil)
		S.busy = false
		verify(char, hum, record)
	end)

	local takeOff = M.outfits.takeOff
	function M.outfits.takeOff()
		S.restore()
		takeOff()
	end
end

function M.copy.animations(target)
	local animate = target.Character and target.Character:FindFirstChild("Animate")
	local data = {}
	for _, folder in ipairs(animate and animate:GetChildren() or {}) do
		for _, animation in ipairs(folder:GetChildren()) do
			if animation:IsA("Animation") then
				data[folder.Name] = data[folder.Name] or {}
				data[folder.Name][animation.Name] = animation.AnimationId
			end
		end
	end
	return data
end

function M.copy.pack(data, only)
	if not M.packs.apply(data, only) then return false end
	M.outfits.pack = true
	return true
end

function M.copy.select(target)
	M.copy.clear()
	M.copy.target = target
	M.copy.grid.Visible, M.copy.menu.Visible, M.copy.stage.Visible = false, true, true
	local token = M.copy.token
	M.copy.view(M.copy.stage, target, UDim2.new(), UDim2.fromScale(1, 1))
	M.copy.status.Text = "Loading..."
	task.spawn(function()
		local character = target.Character
		local sourceHum = character and character:FindFirstChildOfClass("Humanoid")
		if not sourceHum then M.copy.status.Text = "This player has no character" return end
		local description = M.skin.read(target)
		if token ~= M.copy.token then return end
		M.copy.status.Text = "@" .. target.Name

		local function myHumanoid()
			return M.player.Character and M.player.Character:FindFirstChildOfClass("Humanoid")
		end
		local function same()
			local humanoid = myHumanoid()
			return humanoid and target.Character == character and character.Parent and humanoid.RigType == sourceHum.RigType
		end
		local function keys(list)
			return M.skin.run(function(record, used)
				if not same() then return false end
				for _, key in ipairs(list) do M.skin.take(record, used, character, key) end
				return next(used) ~= nil
			end)
		end
		local function body(fields)
			return M.skin.run(function(record, used)
				if not same() then return false end
				M.skin.fields(record, used, description, fields)
			end)
		end
		local function pack(data, only)
			return M.skin.run(function(record, used)
				record.Pack = record.Pack and table.clone(record.Pack) or {}
				for folder, animations in pairs(data) do
					if not only or folder == only or only == "swim" and folder == "swimidle" then record.Pack[folder] = animations end
				end
				used.Pack = true
			end)
		end
		local function run(callback)
			if M.outfits.busy or M.skin.busy then return false end
			M.outfits.busy = true
			M.copy.status.Text = "Applying..."
			local ok, done = pcall(callback)
			M.outfits.busy = false
			local success = ok and done ~= false
			M.copy.status.Text = success and "Done (only you can see it)" or "Can't copy this"
			return success
		end

		for i, object in ipairs(character:GetChildren()) do object:SetAttribute("MinervaIndex", i) end
		local old = character.Archivable
		character.Archivable = true
		local template = character:Clone()
		character.Archivable = old
		if not template then M.copy.status.Text = "Can't read this character" return end
		for _, object in ipairs(template:GetDescendants()) do
			if object:IsA("LuaSourceContainer") or object:IsA("Sound") or object:IsA("Tool") or object:IsA("BillboardGui") or object:IsA("ForceField") then
				object:Destroy()
			elseif object:IsA("BasePart") then
				object.Anchored = true
			end
		end
		if template:FindFirstChild("HumanoidRootPart") then template:PivotTo(CFrame.new()) end

		local function shot(parent, keep, names, minimum)
			local view = M.create("ViewportFrame", {Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -34), BackgroundTransparency = 1, Ambient = Color3.fromRGB(190, 190, 190), Parent = parent})
			local model = template:Clone()
			local low, high = Vector3.one * math.huge, Vector3.one * -math.huge
			local function include(part)
				local half = part.Size / 2
				local c = part.CFrame
				local extent = Vector3.new(
					math.abs(c.RightVector.X) * half.X + math.abs(c.UpVector.X) * half.Y + math.abs(c.LookVector.X) * half.Z,
					math.abs(c.RightVector.Y) * half.X + math.abs(c.UpVector.Y) * half.Y + math.abs(c.LookVector.Y) * half.Z,
					math.abs(c.RightVector.Z) * half.X + math.abs(c.UpVector.Z) * half.Y + math.abs(c.LookVector.Z) * half.Z)
				low, high = low:Min(part.Position - extent), high:Max(part.Position + extent)
			end
			local focus
			for _, child in ipairs(model:GetChildren()) do
				if child:IsA("Accessory") or child:IsA("Clothing") or child:IsA("ShirtGraphic") then
					if not keep or not keep(child) then
						child:Destroy()
					elseif child:IsA("Accessory") and not names then
						focus = child:FindFirstChild("Handle")
					end
				elseif child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" then
					if names and not names[child.Name] then child.Transparency = 1 end
				end
			end
			if focus then
				include(focus)
			else
				for _, child in ipairs(model:GetChildren()) do
					if child:IsA("BasePart") and child.Name ~= "HumanoidRootPart" and (not names or names[child.Name]) then include(child) end
				end
			end
			if low.X > high.X then low, high = -Vector3.one, Vector3.one end
			local center, size = (low + high) / 2, high - low
			local distance = math.max(math.max(size.X, size.Y) * 1.6, minimum or 3) + size.Z / 2
			local side = focus and center.Z > 0.45 and 1 or -1
			M.create("WorldModel", {Parent = view}, {model})
			view.CurrentCamera = M.create("Camera", {FieldOfView = 40, CFrame = CFrame.lookAt(center + Vector3.new(0, 0, side * distance), center), Parent = view})
		end

		local function picture(parent, image, fallback)
			M.create("TextLabel", {Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -34), BackgroundTransparency = 1, Text = image and "" or fallback, Font = Enum.Font.BuilderSansBold, TextSize = 36, TextColor3 = M.theme.muted, Parent = parent})
			if image then
				M.create("ImageLabel", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), Size = UDim2.fromOffset(100, 100), BackgroundTransparency = 1, Image = image, ScaleType = Enum.ScaleType.Fit, Parent = parent})
			end
		end

		local function thumb(id)
			id = tonumber(id)
			return id and id > 0 and "rbxthumb://type=Asset&id=" .. id .. "&w=150&h=150" or nil
		end

		local grid = M.studio.box("ScrollingFrame", {Position = UDim2.fromOffset(0, 40), Size = UDim2.fromOffset(532, 386), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y, ScrollBarThickness = 3}, nil, nil, M.copy.menu)
		M.create("UIGridLayout", {CellSize = UDim2.fromOffset(124, 148), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid})
		M.create("UIPadding", {PaddingTop = UDim.new(0, 3), PaddingLeft = UDim.new(0, 3), Parent = grid})

		local order, current = 0, 0
		local function card(title, draw, callback)
			order += 1
			local button = M.create("TextButton", {LayoutOrder = order, Text = "", AutoButtonColor = false, BackgroundColor3 = M.theme.card, Parent = grid}, {M.corner(12)})
			local stroke = M.stroke(button, "line")
			draw(button)
			local label = M.create("TextLabel", {Position = UDim2.new(0, 6, 1, -30), Size = UDim2.new(1, -12, 0, 26), BackgroundTransparency = 1, Text = title, Font = Enum.Font.BuilderSansBold, TextSize = 13, TextColor3 = M.theme.text, TextTruncate = Enum.TextTruncate.AtEnd, Parent = button})
			M.bounce(button)
			button.Activated:Connect(function()
				if run(callback) and label.Parent then
					label.Text = "✓ " .. title
					stroke.Color = M.theme.accent
				end
			end)
		end

		local objects = character:GetChildren()
		local function items(clothing)
			local found = {}
			for _, object in ipairs(objects) do
				local isItem = object:IsA("Accessory")
				if isItem and (M.clothing.types[object.AccessoryType.Name] == true) == clothing or clothing and (object:IsA("Clothing") or object:IsA("ShirtGraphic")) then
					table.insert(found, object)
				end
			end
			return found
		end
		local function worn(object)
			local index = object:GetAttribute("MinervaIndex")
			return function(child) return child:GetAttribute("MinervaIndex") == index end
		end

		local slots = {
			Head = {Head = true},
			Torso = {UpperTorso = true, LowerTorso = true, Torso = true},
			LeftArm = {LeftUpperArm = true, LeftLowerArm = true, LeftHand = true, ["Left Arm"] = true},
			RightArm = {RightUpperArm = true, RightLowerArm = true, RightHand = true, ["Right Arm"] = true},
			LeftLeg = {LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true, ["Left Leg"] = true},
			RightLeg = {RightUpperLeg = true, RightLowerLeg = true, RightFoot = true, ["Right Leg"] = true}
		}

		local function all() return true end
		local tabs = {}

		tabs.Clothing = function(alive)
			local list = items(true)
			if #list == 0 then return end
			card("All clothing", function(b) shot(b, function(c) return not c:IsA("Accessory") or M.clothing.types[c.AccessoryType.Name] == true end) end, function() return keys({"Clothing"}) end)
			for _, object in ipairs(list) do
				card(object:IsA("Accessory") and object.Name or object.ClassName == "ShirtGraphic" and "T-Shirt" or object.ClassName, function(b) shot(b, worn(object)) end, function() return M.skin.piece(object) end)
				task.wait()
				if not alive() then return end
			end
		end

		tabs.Accessories = function(alive)
			local list = items(false)
			if #list == 0 then return end
			card("All accessories", function(b) shot(b, function(c) return c:IsA("Accessory") end, slots.Head, 7) end, function() return keys({"Accessories"}) end)
			for _, object in ipairs(list) do
				card(object.Name, function(b) shot(b, worn(object), nil, 2.5) end, function() return M.skin.piece(object) end)
				task.wait()
				if not alive() then return end
			end
		end

		tabs.Body = function(alive)
			card("Face", function(b) shot(b, nil, slots.Head, 2.5) end, function() return keys({"Face"}) end)
			card("Skin color", function(b) shot(b) end, function() return keys({"Colors"}) end)
			if not description then return end
			card("Height and width", function(b) shot(b, all) end, function() return body(M.skin.scales) end)
			card("All body parts", function(b) shot(b) end, function() return body(M.body.order) end)
			for _, name in ipairs(M.body.order) do
				card(name, function(b) shot(b, nil, slots[name], 2.5) end, function() return body({name}) end)
				task.wait()
				if not alive() then return end
			end
		end

		tabs.Animations = function()
			local data = M.copy.animations(target)
			if not next(data) then return end
			local function image(folder)
				return description and thumb(description[string.upper(string.sub(folder, 1, 1)) .. string.sub(folder, 2) .. "Animation"])
			end
			card("All animations", function(b) picture(b, image("run") or image("idle"), "▶") end, function() return pack(data) end)
			for _, folder in ipairs({"idle", "walk", "run", "jump", "fall", "climb", "swim"}) do
				if data[folder] then
					card(string.upper(string.sub(folder, 1, 1)) .. string.sub(folder, 2), function(b) picture(b, image(folder), "▶") end, function() return pack(data, folder) end)
				end
			end
		end

		tabs.Emotes = function()
			if not description then return end
			for name, ids in pairs(description:GetEmotes()) do
				card(name, function(b) picture(b, thumb(ids[1]), "♪") end, function()
					local animation = ids[1] and M.emotes.animation(ids[1])
					local humanoid = myHumanoid()
					if not (animation and humanoid) then return false end
					M.emotes.stop()
					M.emotes.track = M.emotes.load(humanoid:FindFirstChildOfClass("Animator"), animation)
					M.emotes.playing = name
				end)
			end
		end

		local buttons = {}
		local empty = M.create("TextLabel", {Position = UDim2.fromOffset(0, 190), Size = UDim2.fromOffset(532, 30), BackgroundTransparency = 1, Text = "Nothing here", Font = Enum.Font.BuilderSans, TextSize = 15, TextColor3 = M.theme.muted, Visible = false, Parent = M.copy.menu})
		local function open(name)
			current += 1
			local mine = current
			for key, button in pairs(buttons) do
				button.BackgroundColor3 = key == name and M.theme.accent or M.theme.card
				button.TextColor3 = key == name and M.theme.bg or M.theme.text
			end
			for _, child in ipairs(grid:GetChildren()) do
				if child:IsA("GuiObject") then child:Destroy() end
			end
			grid.CanvasPosition, empty.Visible, order = Vector2.zero, false, 0
			task.spawn(function()
				tabs[name](function() return mine == current and token == M.copy.token end)
				if mine == current and token == M.copy.token then empty.Visible = order == 0 end
			end)
		end

		for i, name in ipairs({"Clothing", "Accessories", "Body", "Animations", "Emotes"}) do
			buttons[name] = M.studio.button(name, {Position = UDim2.fromOffset((i - 1) * 108, 0), Size = UDim2.fromOffset(100, 32)}, "card", "text", M.copy.menu, function() open(name) end)
		end
		M.studio.button("Copy whole skin", {Position = UDim2.fromOffset(0, 434), Size = UDim2.fromOffset(372, 38)}, "accent", "bg", M.copy.menu, function()
			run(function()
				return M.skin.run(function(record, used)
					if not same() then return false end
					for _, key in ipairs({"Clothing", "Colors", "Face", "Accessories"}) do M.skin.take(record, used, character, key) end
					if description then M.skin.fields(record, used, description, M.skin.all) end
					local data = M.copy.animations(target)
					if next(data) then record.Pack, used.Pack = data, true end
				end)
			end)
		end)
		M.studio.button("Restore mine", {Position = UDim2.fromOffset(380, 434), Size = UDim2.fromOffset(152, 38)}, "card", "text", M.copy.menu, function()
			run(function() M.settings.clear() end)
		end)
		open("Clothing")
	end)
end

function M.copy.open(state)
	M.profile.set(false)
	M.filters.set(false)
	M.copy.frame.Visible = state
	M.window.Visible = not state
	if state then
		M.copy.scale.Scale = M.fit() * 0.9
		M.tween(M.copy.scale, 0.3, {Scale = M.fit()}, Enum.EasingStyle.Back)
		M.copy.players()
	else
		M.copy.clear()
	end
end

M.studio.button("Back", {Position = UDim2.fromOffset(778, 10), Size = UDim2.fromOffset(86, 30)}, "accent", "bg", M.copy.frame, function()
	if M.copy.target then M.copy.players() else M.copy.open(false) end
end)
M.copy.entry = M.studio.button("❐  Copy avatar", {Position = UDim2.fromOffset(0, 354), Size = UDim2.new(1, 0, 0, 34), ClipsDescendants = true}, "card", "text", M.side, function() M.copy.open(true) end)

do
	local gui = M.create("ScreenGui", {Name = "MinervaLoader", ResetOnSpawn = false, DisplayOrder = 1001, IgnoreGuiInset = true, Parent = M.parent})
	local box = M.create("CanvasGroup", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(320, 200), BackgroundColor3 = M.theme.bg, GroupTransparency = 1, Parent = gui}, {M.corner(18)})
	M.stroke(box, "line")
	local logo = M.create("ImageLabel", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 62), Size = UDim2.fromOffset(56, 56), BackgroundTransparency = 1, Image = M.theme.logo, ScaleType = Enum.ScaleType.Fit, Parent = box})
	M.create("TextLabel", {Position = UDim2.fromOffset(0, 102), Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Text = "Minerva", Font = Enum.Font.BuilderSansBold, TextSize = 22, TextColor3 = M.theme.text, Parent = box})
	local percent = M.create("TextLabel", {Position = UDim2.fromOffset(0, 128), Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1, Text = "0%", Font = Enum.Font.BuilderSans, TextSize = 14, TextColor3 = M.theme.muted, Parent = box})
	local track = M.create("Frame", {Position = UDim2.fromOffset(60, 166), Size = UDim2.fromOffset(200, 3), BorderSizePixel = 0, BackgroundColor3 = M.theme.line, Parent = box}, {M.corner(2)})
	local fill = M.create("Frame", {Size = UDim2.fromScale(0, 1), BorderSizePixel = 0, BackgroundColor3 = M.theme.accent, Parent = track}, {M.corner(2)})
	M.gui.Enabled = false
	M.tween(box, 0.5, {GroupTransparency = 0})
	M.tween(logo, 1.4, {Size = UDim2.fromOffset(64, 64)}, Enum.EasingStyle.Sine)
	M.tween(fill, 7, {Size = UDim2.fromScale(1, 1)}, Enum.EasingStyle.Linear)
	local started = os.clock()
	while os.clock() - started < 7 do
		percent.Text = math.floor((os.clock() - started) / 7 * 100) .. "%"
		task.wait(0.05)
	end
	percent.Text = "100%"
	M.tween(box, 0.35, {GroupTransparency = 1}).Completed:Wait()
	gui:Destroy()
	if not M.gui.Parent then return end
	M.gui.Enabled = true
end

M.tween(M.scale, 0.55, {Scale = M.fit()}, Enum.EasingStyle.Back)
M.emotes.show("Clothing")
