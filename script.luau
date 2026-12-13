-- GLOBAL TOP | Muscle Legends (с прокруткой и живыми данными)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("GlobalTop")
if old then
	old:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "GlobalTop"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(350, 320)
main.Position = UDim2.new(0.5, -175, 0.5, -160)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 27)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 210, 70)
stroke.Thickness = 1.2
stroke.Transparency = 0.4
stroke.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -46, 0, 38)
title.Position = UDim2.fromOffset(10, 2)
title.BackgroundTransparency = 1
title.Text = "🌍 GLOBAL TOP | MUSCLE LEGENDS"
title.TextColor3 = Color3.fromRGB(255, 210, 70)
title.TextXAlignment = Enum.TextXAlignment.Left
title.TextSize = 14
title.Font = Enum.Font.GothamBold
title.Parent = main

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.fromOffset(24, 24)
closeBtn.Position = UDim2.new(1, -34, 0, 8)
closeBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 58)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(235, 95, 95)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = main
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local categories = {
	"Strength",
	"Boxing Wins",
	"Boss Kills",
	"Christmas Event",
	"Overall TOP"
}

local selected = "Strength"

-- Поиск живых данных с доски BossKillsLeaderboard
local function getLiveBossKillsRows()
	local folder = Workspace:FindFirstChild("ChristmasGingerbreadAvoid")
	local board = folder and folder:FindFirstChild("BossKillsLeaderboard")
	if not board then
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj.Name == "BossKillsLeaderboard" then
				board = obj
				break
			end
		end
	end

	local sGui = nil
	if board then
		sGui = board:FindFirstChildWhichIsA("SurfaceGui", true)
	end
	if not sGui and board then
		local roots = { Workspace, playerGui }
		pcall(function() table.insert(roots, CoreGui) end)
		for _, r in ipairs(roots) do
			for _, d in ipairs(r:GetDescendants()) do
				if d:IsA("SurfaceGui") and d.Adornee == board then
					sGui = d
					break
				end
			end
			if sGui then break end
		end
	end
	if not sGui and folder then
		sGui = folder:FindFirstChildWhichIsA("SurfaceGui", true)
	end

	local rows = {}
	if sGui then
		local src = sGui:FindFirstChildWhichIsA("ScrollingFrame", true) or sGui
		if src:IsA("ScrollingFrame") then
			pcall(function() src.ScrollingEnabled = true end)
		end

		local items = {}
		for _, ch in ipairs(src:GetChildren()) do
			if ch:IsA("GuiObject") and ch.Visible then
				table.insert(items, ch)
			end
		end
		table.sort(items, function(a, b)
			if a.LayoutOrder ~= b.LayoutOrder then
				return a.LayoutOrder < b.LayoutOrder
			end
			return a.Position.Y.Offset < b.Position.Y.Offset
		end)

		for _, it in ipairs(items) do
			local parts = {}
			if it:IsA("TextLabel") or it:IsA("TextButton") then
				local t = it.Text:gsub("%s+", " "):match("^%s*(.-)%s*$")
				if t ~= "" then table.insert(parts, t) end
			end
			for _, sub in ipairs(it:GetDescendants()) do
				if (sub:IsA("TextLabel") or sub:IsA("TextButton")) and sub.Visible then
					local t = sub.Text:gsub("%s+", " "):match("^%s*(.-)%s*$")
					if t ~= "" then table.insert(parts, t) end
				end
			end
			if #parts > 0 then
				table.insert(rows, table.concat(parts, "   |   "))
			end
		end
	end

	if #rows == 0 then
		return {
			"Доска BossKillsLeaderboard ещё не прогрузилась",
			"Подойди ближе к доске — обновится само"
		}
	end

	return rows
end

-- Сбор живой статистики игроков с сервера под остальные вкладки
local function getServerCategoryRows(category)
	local entries = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		local ls = plr:FindFirstChild("leaderstats")
		local val = 0
		local rawText = "0"

		local function checkStatObj(obj)
			if obj and (obj:IsA("NumberValue") or obj:IsA("IntValue")) then
				val = tonumber(obj.Value) or 0
				rawText = tostring(obj.Value)
				return true
			end
			return false
		end

		if ls then
			if category == "Strength" then
				checkStatObj(ls:FindFirstChild("Strength"))
			elseif category == "Boxing Wins" then
				checkStatObj(ls:FindFirstChild("Boxing Wins") or ls:FindFirstChild("Wins"))
			elseif category == "Christmas Event" then
				checkStatObj(ls:FindFirstChild("Christmas") or ls:FindFirstChild("Candy") or ls:FindFirstChild("Snowflakes"))
			else
				for _, st in ipairs(ls:GetChildren()) do
					if checkStatObj(st) then break end
				end
			end
		end

		table.insert(entries, {
			name = plr.Name,
			val = val,
			text = rawText
		})
	end

	table.sort(entries, function(a, b)
		return a.val > b.val
	end)

	local out = {}
	for i, e in ipairs(entries) do
		table.insert(out, "#" .. i .. "   " .. e.name .. "   |   " .. e.text)
	end
	if #out == 0 then
		out = { "Нет данных игроков на сервере" }
	end
	return out
end

local function getCategoryRows(category)
	if category == "Boss Kills" then
		return getLiveBossKillsRows()
	end
	return getServerCategoryRows(category)
end

local buttons = Instance.new("Frame")
buttons.Position = UDim2.fromOffset(10, 44)
buttons.Size = UDim2.new(1, -20, 0, 34)
buttons.BackgroundTransparency = 1
buttons.Parent = main

local layoutBtns = Instance.new("UIListLayout")
layoutBtns.FillDirection = Enum.FillDirection.Horizontal
layoutBtns.HorizontalAlignment = Enum.HorizontalAlignment.Center
layoutBtns.Padding = UDim.new(0, 4)
layoutBtns.Parent = buttons

-- Заменили Frame на ScrollingFrame с авторазмером контента
local list = Instance.new("ScrollingFrame")
list.Position = UDim2.fromOffset(10, 86)
list.Size = UDim2.new(1, -20, 1, -94)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 5
list.ScrollingEnabled = true
list.ElasticBehavior = Enum.ElasticBehavior.Always
list.Parent = main

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 5)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = list

listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	list.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 8)
end)

local categoryButtons = {}
local lastRenderedKey = ""

local function showTop(category, force)
	selected = category

	for catName, btn in pairs(categoryButtons) do
		btn.BackgroundColor3 = (catName == selected)
			and Color3.fromRGB(95, 78, 32)
			or Color3.fromRGB(55, 55, 70)
	end

	local rows = getCategoryRows(category)
	local key = category .. "\n" .. table.concat(rows, "\n")
	if not force and key == lastRenderedKey then
		return
	end
	lastRenderedKey = key

	for _, v in ipairs(list:GetChildren()) do
		if v:IsA("TextLabel") then
			v:Destroy()
		end
	end

	for i, lineText in ipairs(rows) do
		local row = Instance.new("TextLabel")
		row.Size = UDim2.new(1, -8, 0, 36)
		row.LayoutOrder = i
		row.BackgroundColor3 = (i == 1) and Color3.fromRGB(68, 56, 26) or Color3.fromRGB(38, 38, 48)
		row.BorderSizePixel = 0
		row.TextColor3 = (i == 1) and Color3.fromRGB(255, 225, 110) or Color3.fromRGB(255, 255, 255)
		row.TextSize = 12
		row.Font = Enum.Font.GothamBold
		row.Text = lineText
		row.TextWrapped = true
		row.Parent = list
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)
	end
end

for _, category in ipairs(categories) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.2, -4, 1, 0)
	btn.BackgroundColor3 = Color3.fromRGB(55, 55, 70)
	btn.BorderSizePixel = 0
	btn.Text = category
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.TextSize = 9
	btn.TextWrapped = true
	btn.Font = Enum.Font.GothamBold
	btn.Parent = buttons
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
	categoryButtons[category] = btn

	btn.MouseButton1Click:Connect(function()
		showTop(category, true)
	end)
end

closeBtn.MouseButton1Click:Connect(function()
	running = false
	gui:Destroy()
end)

showTop("Strength", true)

local running = true
task.spawn(function()
	while running do
		pcall(function()
			showTop(selected, false)
		end)
		task.wait(2)
	end
end)
