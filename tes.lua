-- ==========================================
-- DAFTAR USERNAME YANG DIBANNED (BEBAS DIUBAH)
-- ==========================================
local NV_BANNED_USERS = {
	"@",
	"@",
	"@",
	"@",
	"@",
}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local VirtualUser = game:GetService("VirtualUser")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

if type(_G.NVCleanup) == "function" then
	pcall(_G.NVCleanup)
end

local function getGuiParent()
	local ok, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and core then
		return core
	end
	return player and player:FindFirstChildOfClass("PlayerGui")
end

local parentGui = getGuiParent()
if parentGui then
	for _, oldName in ipairs({ "NV_UI", "NV_KeySystemUI", "NV_BanScreenUI", "NV_TestUI" }) do
		local old = parentGui:FindFirstChild(oldName)
		if old then
			pcall(function()
				old:Destroy()
			end)
		end
	end
end

local function normalizeUsername(str)
	if type(str) ~= "string" then return "" end
	local cleaned = str:match("^%s*(.-)%s*$") or ""
	cleaned = cleaned:gsub("^@", "")
	return string.lower(cleaned)
end

local function isUserBanned()
	local currentName = normalizeUsername(player and player.Name or "")
	if currentName == "" or type(NV_BANNED_USERS) ~= "table" then
		return false
	end
	for _, bannedEntry in ipairs(NV_BANNED_USERS) do
		if normalizeUsername(bannedEntry) == currentName then
			return true
		end
	end
	return false
end

local function showBanScreen()
	if not parentGui then return end
	local banGui = Instance.new("ScreenGui")
	banGui.Name = "NV_BanScreenUI"
	banGui.ResetOnSpawn = false
	banGui.IgnoreGuiInset = true
	banGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	banGui.DisplayOrder = 1000000
	banGui.Parent = parentGui

	local backdrop = Instance.new("Frame")
	backdrop.Size = UDim2.fromScale(1, 1)
	backdrop.BackgroundColor3 = Color3.fromRGB(10, 11, 15)
	backdrop.BackgroundTransparency = 0.25
	backdrop.BorderSizePixel = 0
	backdrop.Active = true
	backdrop.Parent = banGui

	local card = Instance.new("Frame")
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(330, 162)
	card.BackgroundColor3 = Color3.fromRGB(16, 17, 21)
	card.BorderSizePixel = 0
	card.Parent = backdrop
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(214, 48, 56)
	stroke.Thickness = 1.6
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = card

	local errorLbl = Instance.new("TextLabel")
	errorLbl.Size = UDim2.new(1, -24, 0, 24)
	errorLbl.Position = UDim2.fromOffset(12, 14)
	errorLbl.BackgroundTransparency = 1
	errorLbl.Text = "EROR"
	errorLbl.TextColor3 = Color3.fromRGB(214, 48, 56)
	errorLbl.Font = Enum.Font.GothamBlack
	errorLbl.TextSize = 16
	errorLbl.TextXAlignment = Enum.TextXAlignment.Center
	errorLbl.TextYAlignment = Enum.TextYAlignment.Center
	errorLbl.TextStrokeTransparency = 1
	errorLbl.Parent = card

	local banMessage = Instance.new("TextLabel")
	banMessage.Size = UDim2.new(1, -28, 0, 42)
	banMessage.Position = UDim2.fromOffset(14, 52)
	banMessage.BackgroundTransparency = 1
	banMessage.Text = "You have been banned by Developer"
	banMessage.TextColor3 = Color3.fromRGB(242, 244, 248)
	banMessage.TextWrapped = true
	banMessage.Font = Enum.Font.GothamBlack
	banMessage.TextSize = 15
	banMessage.TextXAlignment = Enum.TextXAlignment.Center
	banMessage.TextYAlignment = Enum.TextYAlignment.Center
	banMessage.TextStrokeTransparency = 1
	banMessage.Parent = card

	local devHandleLbl = Instance.new("TextLabel")
	devHandleLbl.Size = UDim2.new(1, -28, 0, 18)
	devHandleLbl.Position = UDim2.fromOffset(14, 98)
	devHandleLbl.BackgroundTransparency = 1
	devHandleLbl.Text = "@2ixty"
	devHandleLbl.TextColor3 = Color3.fromRGB(214, 48, 56)
	devHandleLbl.Font = Enum.Font.GothamBold
	devHandleLbl.TextSize = 10.5
	devHandleLbl.TextXAlignment = Enum.TextXAlignment.Center
	devHandleLbl.TextYAlignment = Enum.TextYAlignment.Center
	devHandleLbl.TextStrokeTransparency = 1
	devHandleLbl.Parent = card

	_G.NVCleanup = function()
		pcall(function()
			banGui.Enabled = false
			banGui:Destroy()
		end)
		_G.NVCleanup = nil
	end
end

local function launchMainScript()
	if not parentGui then return end

	local COL_BG_DARK = Color3.fromRGB(16, 17, 21)
	local COL_BG_ELEV = Color3.fromRGB(23, 25, 31)
	local COL_TOGGLE_OFF = Color3.fromRGB(54, 58, 70)
	local COL_RED_SOFT = Color3.fromRGB(214, 48, 56)
	local COL_RED_ACTIVE = Color3.fromRGB(196, 38, 46)
	local COL_DIVIDER = Color3.fromRGB(185, 34, 42)
	local COL_WHITE_SOFT = Color3.fromRGB(242, 244, 248)
	local COL_BLACK_DOT = Color3.fromRGB(10, 11, 15)
	local COL_PLACEHOLDER = Color3.fromRGB(145, 150, 162)
	local COL_LOCKED_BG = Color3.fromRGB(36, 38, 46)
	local COL_LOCKED_TXT = Color3.fromRGB(122, 127, 140)
	local COL_KEY_BG = Color3.fromRGB(38, 42, 54)
	local COL_KEY_ACTIVE = Color3.fromRGB(214, 140, 48)

	local function addDivider(parentFrame)
		local div = Instance.new("Frame")
		div.Name = "RowDivider"
		div.Size = UDim2.new(1, 0, 0, 1)
		div.Position = UDim2.new(0, 0, 1, -1)
		div.BackgroundColor3 = COL_DIVIDER
		div.BackgroundTransparency = 0.55
		div.BorderSizePixel = 0
		div.Parent = parentFrame
		return div
	end

	local function safeRequire(inst)
		if not inst or not inst:IsA("ModuleScript") then return nil end
		local ok, res = pcall(require, inst)
		return ok and res or nil
	end

	local serverState = nil
	local vipCmdRemote = nil
	local adminCmdRemote = nil
	local charDataRemote = nil

	pcall(function()
		local services = ReplicatedStorage:FindFirstChild("Services")
		local dataSvc = services and services:FindFirstChild("Data")
		serverState = safeRequire(dataSvc and dataSvc:FindFirstChild("ServerStateRegistryService"))
	end)

	pcall(function()
		local remotes = ReplicatedStorage:FindFirstChild("Remotes")
		if remotes then
			local adminFolder = remotes:FindFirstChild("Admin")
			if adminFolder then
				vipCmdRemote = adminFolder:FindFirstChild("VIPCommand")
				adminCmdRemote = adminFolder:FindFirstChild("Command")
			end
			local regFolder = remotes:FindFirstChild("Registry")
			if regFolder then
				charDataRemote = regFolder:FindFirstChild("UpdateCharacterDataRegistry")
			end
		end
	end)

	local specialRoundList = { "None" }
	pcall(function()
		local infoFolder = ReplicatedStorage:FindFirstChild("Info")
		local srFolder = infoFolder and infoFolder:FindFirstChild("SpecialRounds")
		if srFolder then
			for _, ch in ipairs(srFolder:GetChildren()) do
				if ch:IsA("ModuleScript") then
					table.insert(specialRoundList, ch.Name)
				end
			end
			table.sort(specialRoundList, function(a, b)
				if a == "None" then return true end
				if b == "None" then return false end
				return string.lower(a) < string.lower(b)
			end)
		end
	end)

	local skyPresets = {
		["aesthetic"] = { SkyboxBk = "rbxassetid://1417494030", SkyboxDn = "rbxassetid://1417494146", SkyboxFt = "rbxassetid://1417494253", SkyboxLf = "rbxassetid://1417494402", SkyboxRt = "rbxassetid://1417494499", SkyboxUp = "rbxassetid://1417494643", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["aesthetic 2"] = { SkyboxBk = "rbxassetid://600830446", SkyboxDn = "rbxassetid://600831635", SkyboxFt = "rbxassetid://600832720", SkyboxLf = "rbxassetid://600886090", SkyboxRt = "rbxassetid://600833862", SkyboxUp = "rbxassetid://600835177", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["aesthetic 3"] = { SkyboxBk = "rbxassetid://151165214", SkyboxDn = "rbxassetid://151165197", SkyboxFt = "rbxassetid://151165224", SkyboxLf = "rbxassetid://151165191", SkyboxRt = "rbxassetid://151165206", SkyboxUp = "rbxassetid://151165227", StarCount = 500, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["aesthetic mountains"] = { SkyboxBk = "rbxassetid://15470198023", SkyboxDn = "rbxassetid://15470151245", SkyboxFt = "rbxassetid://15470200128", SkyboxLf = "rbxassetid://15470202648", SkyboxRt = "rbxassetid://15470204862", SkyboxUp = "rbxassetid://15470207755", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11, MoonTextureId = "rbxassetid://6444320592" },
		["alien"] = { SkyboxBk = "rbxassetid://159248188", SkyboxDn = "rbxassetid://159248183", SkyboxFt = "rbxassetid://159248187", SkyboxLf = "rbxassetid://159248173", SkyboxRt = "rbxassetid://159248192", SkyboxUp = "rbxassetid://159248176", StarCount = 0, SunAngularSize = 21, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["ame"] = { SkyboxBk = "rbxassetid://160185927", SkyboxDn = "rbxassetid://160185945", SkyboxFt = "rbxassetid://160186027", SkyboxLf = "rbxassetid://160186075", SkyboxRt = "rbxassetid://160186126", SkyboxUp = "rbxassetid://160186148", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11, MoonTextureId = "rbxassetid://6444320592" },
		["antartica"] = { SkyboxBk = "rbxassetid://2118763079", SkyboxDn = "rbxassetid://2118766919", SkyboxFt = "rbxassetid://2118765204", SkyboxLf = "rbxassetid://2118764070", SkyboxRt = "rbxassetid://2118761853", SkyboxUp = "rbxassetid://2118766003", StarCount = 3000, SunAngularSize = 21 },
		["art"] = { SkyboxBk = "rbxassetid://9831762777", SkyboxDn = "rbxassetid://9831764283", SkyboxFt = "rbxassetid://9831766232", SkyboxLf = "rbxassetid://9831768023", SkyboxRt = "rbxassetid://9831768909", SkyboxUp = "rbxassetid://9831769868", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11, MoonTextureId = "rbxassetid://6444320592" },
		["beach"] = { SkyboxBk = "rbxassetid://173380597", SkyboxDn = "rbxassetid://173380627", SkyboxFt = "rbxassetid://173380642", SkyboxLf = "rbxassetid://173380671", SkyboxRt = "rbxassetid://173380774", SkyboxUp = "rbxassetid://173380790", StarCount = 0, SunAngularSize = 21, MoonAngularSize = 11, MoonTextureId = "rbxassetid://6444320592" },
		["better night"] = { SkyboxBk = "rbxassetid://15470289121", SkyboxDn = "rbxassetid://15470291746", SkyboxFt = "rbxassetid://15470294431", SkyboxLf = "rbxassetid://15470297162", SkyboxRt = "rbxassetid://15470299887", SkyboxUp = "rbxassetid://15470303050", StarCount = 3000 },
		["better night 2"] = { SkyboxBk = "rbxassetid://248431616", SkyboxDn = "rbxassetid://248431677", SkyboxFt = "rbxassetid://248431598", SkyboxLf = "rbxassetid://248431686", SkyboxRt = "rbxassetid://248431611", SkyboxUp = "rbxassetid://248431605", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 1.5, MoonTextureId = "rbxassetid://6444320592" },
		["better night 3"] = { SkyboxBk = "rbxassetid://2670643994", SkyboxDn = "rbxassetid://2670643365", SkyboxFt = "rbxassetid://2670643214", SkyboxLf = "rbxassetid://2670643070", SkyboxRt = "rbxassetid://2670644173", SkyboxUp = "rbxassetid://2670644331", StarCount = 500, SunAngularSize = 21, MoonAngularSize = 1.5, MoonTextureId = "rbxassetid://1075087760" },
		["better sky"] = { SkyboxBk = "rbxassetid://591058823", SkyboxDn = "rbxassetid://591059876", SkyboxFt = "rbxassetid://591058104", SkyboxLf = "rbxassetid://591057861", SkyboxRt = "rbxassetid://591057625", SkyboxUp = "rbxassetid://591059642", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["blizzard"] = { SkyboxBk = "rbxassetid://16653221738", SkyboxDn = "rbxassetid://16653222701", SkyboxFt = "rbxassetid://16653224051", SkyboxLf = "rbxassetid://16653225849", SkyboxRt = "rbxassetid://16653227200", SkyboxUp = "rbxassetid://16653228333", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["blue clouds"] = { SkyboxBk = "rbxassetid://591058823", SkyboxDn = "rbxassetid://591059876", SkyboxFt = "rbxassetid://591058104", SkyboxLf = "rbxassetid://591057861", SkyboxRt = "rbxassetid://591057625", SkyboxUp = "rbxassetid://591059642", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["blue planet"] = { SkyboxBk = "rbxassetid://16888989874", SkyboxDn = "rbxassetid://16888991855", SkyboxFt = "rbxassetid://16888995219", SkyboxLf = "rbxassetid://16888998994", SkyboxRt = "rbxassetid://16889000916", SkyboxUp = "rbxassetid://16889004122", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["blue space"] = { SkyboxBk = "rbxassetid://16876541778", SkyboxDn = "rbxassetid://16876543880", SkyboxFt = "rbxassetid://16876546384", SkyboxLf = "rbxassetid://16876548320", SkyboxRt = "rbxassetid://16876550345", SkyboxUp = "rbxassetid://16876552681", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["cloudy"] = { SkyboxBk = "rbxassetid://4495864450", SkyboxDn = "rbxassetid://4495864887", SkyboxFt = "rbxassetid://4495865458", SkyboxLf = "rbxassetid://4495866035", SkyboxRt = "rbxassetid://4495866584", SkyboxUp = "rbxassetid://4495867486", StarCount = 3000 },
		["dark clouds"] = { SkyboxBk = "rbxassetid://190477248", SkyboxDn = "rbxassetid://190477222", SkyboxFt = "rbxassetid://190477200", SkyboxLf = "rbxassetid://190477185", SkyboxRt = "rbxassetid://190477166", SkyboxUp = "rbxassetid://190477146", StarCount = 0, SunAngularSize = 0, MoonAngularSize = 1.5, MoonTextureId = "rbxassetid://6444320592" },
		["dark mountains"] = { SkyboxBk = "rbxassetid://5098814730", SkyboxDn = "rbxassetid://5098815227", SkyboxFt = "rbxassetid://5098815653", SkyboxLf = "rbxassetid://5098816155", SkyboxRt = "rbxassetid://5098820352", SkyboxUp = "rbxassetid://5098819127", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["darkish pink"] = { SkyboxBk = "rbxassetid://570555736", SkyboxDn = "rbxassetid://570555964", SkyboxFt = "rbxassetid://570555800", SkyboxLf = "rbxassetid://570555840", SkyboxRt = "rbxassetid://570555882", SkyboxUp = "rbxassetid://570555929", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11, MoonTextureId = "rbxassetid://6444320592" },
		["dawn"] = { SkyboxBk = "rbxassetid://250381017", SkyboxDn = "rbxassetid://254156892", SkyboxFt = "rbxassetid://250380916", SkyboxLf = "rbxassetid://250380953", SkyboxRt = "rbxassetid://250380985", SkyboxUp = "rbxassetid://250381047", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11 },
		["fake clouds"] = { SkyboxBk = "rbxassetid://8496892810", SkyboxDn = "rbxassetid://8496896250", SkyboxFt = "rbxassetid://8496892810", SkyboxLf = "rbxassetid://8496892810", SkyboxRt = "rbxassetid://8496892810", SkyboxUp = "rbxassetid://8496897504", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["flame"] = { SkyboxBk = "rbxassetid://6286780109", SkyboxDn = "rbxassetid://6286782353", SkyboxFt = "rbxassetid://6286784186", SkyboxLf = "rbxassetid://6286785801", SkyboxRt = "rbxassetid://6286788245", SkyboxUp = "rbxassetid://6286790025", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["flaming sunset"] = { SkyboxBk = "rbxassetid://415688378", SkyboxDn = "rbxassetid://415688193", SkyboxFt = "rbxassetid://415688242", SkyboxLf = "rbxassetid://415688310", SkyboxRt = "rbxassetid://415688274", SkyboxUp = "rbxassetid://415688354", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["fps boost"] = { SkyboxBk = "rbxassetid://11457548274", SkyboxDn = "rbxassetid://11457548274", SkyboxFt = "rbxassetid://11457548274", SkyboxLf = "rbxassetid://11457548274", SkyboxRt = "rbxassetid://11457548274", SkyboxUp = "rbxassetid://11457548274", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["funny storm"] = { SkyboxBk = "rbxassetid://6280934001", SkyboxDn = "rbxassetid://6280935347", SkyboxFt = "rbxassetid://6280936575", SkyboxLf = "rbxassetid://6280938749", SkyboxRt = "rbxassetid://6280940989", SkyboxUp = "rbxassetid://6280942402", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["galaxy"] = { SkyboxBk = "rbxassetid://159454299", SkyboxDn = "rbxassetid://159454296", SkyboxFt = "rbxassetid://159454293", SkyboxLf = "rbxassetid://159454293", SkyboxRt = "rbxassetid://159454293", SkyboxUp = "rbxassetid://159454288", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["galaxy 2"] = { SkyboxBk = "rbxassetid://14164368678", SkyboxDn = "rbxassetid://14164386126", SkyboxFt = "rbxassetid://14164389230", SkyboxLf = "rbxassetid://14164398493", SkyboxRt = "rbxassetid://14164402782", SkyboxUp = "rbxassetid://14164405298", StarCount = 500, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["galaxy 3"] = { SkyboxBk = "rbxassetid://14543264135", SkyboxDn = "rbxassetid://14543358958", SkyboxFt = "rbxassetid://14543257810", SkyboxLf = "rbxassetid://14543275895", SkyboxRt = "rbxassetid://14543280890", SkyboxUp = "rbxassetid://14543371676", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["green haze"] = { SkyboxBk = "rbxassetid://160193404", SkyboxDn = "rbxassetid://160193466", SkyboxFt = "rbxassetid://160193461", SkyboxLf = "rbxassetid://160193469", SkyboxRt = "rbxassetid://160193463", SkyboxUp = "rbxassetid://160193458", SunAngularSize = 0 },
		["hell"] = { SkyboxBk = "rbxassetid://11730840088", SkyboxDn = "rbxassetid://11730842997", SkyboxFt = "rbxassetid://11730849615", SkyboxLf = "rbxassetid://11730852920", SkyboxRt = "rbxassetid://11730855491", SkyboxUp = "rbxassetid://11730857150", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 11, MoonTextureId = "rbxassetid://6444320592" },
		["lunar"] = { SkyboxBk = "rbxassetid://179723991", SkyboxDn = "rbxassetid://179724005", SkyboxFt = "rbxassetid://179724018", SkyboxLf = "rbxassetid://179724029", SkyboxRt = "rbxassetid://179724037", SkyboxUp = "rbxassetid://179724054", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0 },
		["lunar night"] = { SkyboxBk = "rbxassetid://187713366", SkyboxDn = "rbxassetid://187712428", SkyboxFt = "rbxassetid://187712836", SkyboxLf = "rbxassetid://187713755", SkyboxRt = "rbxassetid://187714525", SkyboxUp = "rbxassetid://187712111", StarCount = 0, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["lunar night 2"] = { SkyboxBk = "rbxassetid://14365026085", SkyboxDn = "rbxassetid://14365026242", SkyboxFt = "rbxassetid://14365025735", SkyboxLf = "rbxassetid://14365025904", SkyboxRt = "rbxassetid://14365025444", SkyboxUp = "rbxassetid://14365026442", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["magenta orange"] = { SkyboxBk = "rbxassetid://566616113", SkyboxDn = "rbxassetid://566616232", SkyboxFt = "rbxassetid://566616141", SkyboxLf = "rbxassetid://566616044", SkyboxRt = "rbxassetid://566616082", SkyboxUp = "rbxassetid://566616187", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["midnight"] = { SkyboxBk = "rbxassetid://154185004", SkyboxDn = "rbxassetid://154184960", SkyboxFt = "rbxassetid://154185021", SkyboxLf = "rbxassetid://154184943", SkyboxRt = "rbxassetid://154184972", SkyboxUp = "rbxassetid://154185031", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0 },
		["milkyway"] = { SkyboxBk = "rbxassetid://129876530632297", SkyboxDn = "rbxassetid://108406529909981", SkyboxFt = "rbxassetid://104400530594543", SkyboxLf = "rbxassetid://73372229972523", SkyboxRt = "rbxassetid://87408857415924", SkyboxUp = "rbxassetid://137817405681365", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["moon"] = { SkyboxBk = "rbxassetid://17489386489", SkyboxDn = "rbxassetid://17489387417", SkyboxFt = "rbxassetid://17489388310", SkyboxLf = "rbxassetid://17489389632", SkyboxRt = "rbxassetid://17489391101", SkyboxUp = "rbxassetid://17489393055", StarCount = 3000, SunAngularSize = 21 },
		["mountains"] = { SkyboxBk = "rbxassetid://15359410490", SkyboxDn = "rbxassetid://15359411132", SkyboxFt = "rbxassetid://15359412131", SkyboxLf = "rbxassetid://15359411633", SkyboxRt = "rbxassetid://15359417656", SkyboxUp = "rbxassetid://15359412677", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["nebula"] = { SkyboxBk = "rbxassetid://5260808177", SkyboxDn = "rbxassetid://5260653793", SkyboxFt = "rbxassetid://5260817288", SkyboxLf = "rbxassetid://5260800833", SkyboxRt = "rbxassetid://5260811073", SkyboxUp = "rbxassetid://5260824661", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["nebula 2"] = { SkyboxBk = "rbxassetid://16932794531", SkyboxDn = "rbxassetid://16932797813", SkyboxFt = "rbxassetid://16932800523", SkyboxLf = "rbxassetid://16932803722", SkyboxRt = "rbxassetid://16932806825", SkyboxUp = "rbxassetid://16932810138", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["nebula 3"] = { SkyboxBk = "rbxassetid://17839210699", SkyboxDn = "rbxassetid://17839215896", SkyboxFt = "rbxassetid://17839218166", SkyboxLf = "rbxassetid://17839220800", SkyboxRt = "rbxassetid://17839223605", SkyboxUp = "rbxassetid://17839226876", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["nebula 4"] = { SkyboxBk = "rbxassetid://17103618635", SkyboxDn = "rbxassetid://17103622190", SkyboxFt = "rbxassetid://17103624898", SkyboxLf = "rbxassetid://17103628153", SkyboxRt = "rbxassetid://17103636666", SkyboxUp = "rbxassetid://17103639457", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["nebula 5"] = { SkyboxBk = "rbxassetid://17124357467", SkyboxDn = "rbxassetid://17124359797", SkyboxFt = "rbxassetid://17124362093", SkyboxLf = "rbxassetid://17124365127", SkyboxRt = "rbxassetid://17124367200", SkyboxUp = "rbxassetid://17124369657", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["nebula 6"] = { SkyboxBk = "rbxassetid://16694187412", SkyboxDn = "rbxassetid://16694190947", SkyboxFt = "rbxassetid://16694194795", SkyboxLf = "rbxassetid://16694197080", SkyboxRt = "rbxassetid://16694200892", SkyboxUp = "rbxassetid://16694204069", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11, MoonTextureId = "rbxassetid://6444320592" },
		["nether world"] = { SkyboxBk = "rbxassetid://14365019002", SkyboxDn = "rbxassetid://14365023350", SkyboxFt = "rbxassetid://14365018399", SkyboxLf = "rbxassetid://14365018705", SkyboxRt = "rbxassetid://14365018143", SkyboxUp = "rbxassetid://14365019327", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["new york"] = { SkyboxBk = "rbxassetid://11333973069", SkyboxDn = "rbxassetid://11333969768", SkyboxFt = "rbxassetid://11333964303", SkyboxLf = "rbxassetid://11333971332", SkyboxRt = "rbxassetid://11333982864", SkyboxUp = "rbxassetid://11333967970", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["night mountains"] = { SkyboxBk = "rbxassetid://264908339", SkyboxDn = "rbxassetid://264907909", SkyboxFt = "rbxassetid://264909420", SkyboxLf = "rbxassetid://264909758", SkyboxRt = "rbxassetid://264908886", SkyboxUp = "rbxassetid://264907379", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11 },
		["orange"] = { SkyboxBk = "rbxassetid://150939022", SkyboxDn = "rbxassetid://150939038", SkyboxFt = "rbxassetid://150939047", SkyboxLf = "rbxassetid://150939056", SkyboxRt = "rbxassetid://150939063", SkyboxUp = "rbxassetid://150939082", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["over planet"] = { SkyboxBk = "rbxassetid://165052268", SkyboxDn = "rbxassetid://165052286", SkyboxFt = "rbxassetid://165052328", SkyboxLf = "rbxassetid://165052365", SkyboxRt = "rbxassetid://165052306", SkyboxUp = "rbxassetid://165052345", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11, MoonTextureId = "rbxassetid://6444320592" },
		["pastel"] = { SkyboxBk = "rbxassetid://2128458653", SkyboxDn = "rbxassetid://2128462480", SkyboxFt = "rbxassetid://2128458653", SkyboxLf = "rbxassetid://2128462027", SkyboxRt = "rbxassetid://2128462027", SkyboxUp = "rbxassetid://2128462236", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["pink"] = { SkyboxBk = "rbxassetid://271042516", SkyboxDn = "rbxassetid://271077243", SkyboxFt = "rbxassetid://271042556", SkyboxLf = "rbxassetid://271042310", SkyboxRt = "rbxassetid://271042467", SkyboxUp = "rbxassetid://271077958", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["pink art"] = { SkyboxBk = "rbxassetid://71607054149497", SkyboxDn = "rbxassetid://78865378050055", SkyboxFt = "rbxassetid://104560113223878", SkyboxLf = "rbxassetid://80395333901607", SkyboxRt = "rbxassetid://87570388049514", SkyboxUp = "rbxassetid://79190209626172", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0 },
		["pink mountains"] = { SkyboxBk = "rbxassetid://160188495", SkyboxDn = "rbxassetid://160188614", SkyboxFt = "rbxassetid://160188609", SkyboxLf = "rbxassetid://160188589", SkyboxRt = "rbxassetid://160188597", SkyboxUp = "rbxassetid://160188588", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0 },
		["pinkie"] = { SkyboxBk = "rbxassetid://11555017034", SkyboxDn = "rbxassetid://11555013415", SkyboxFt = "rbxassetid://11555010145", SkyboxLf = "rbxassetid://11555006545", SkyboxRt = "rbxassetid://11555000712", SkyboxUp = "rbxassetid://11554996247", StarCount = 0, SunAngularSize = 0, MoonAngularSize = 1.5, MoonTextureId = "rbxassetid://6444320592" },
		["purple"] = { SkyboxBk = "rbxassetid://8539982183", SkyboxDn = "rbxassetid://8539981943", SkyboxFt = "rbxassetid://8539981721", SkyboxLf = "rbxassetid://8539981424", SkyboxRt = "rbxassetid://8539980766", SkyboxUp = "rbxassetid://8539981085", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["purple 2"] = { SkyboxBk = "rbxassetid://8107841671", SkyboxDn = "rbxassetid://6444884785", SkyboxFt = "rbxassetid://8107841671", SkyboxLf = "rbxassetid://8107841671", SkyboxRt = "rbxassetid://8107841671", SkyboxUp = "rbxassetid://8107849791", StarCount = 3000, SunAngularSize = 11, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["purple 3"] = { SkyboxBk = "rbxassetid://433274085", SkyboxDn = "rbxassetid://433274194", SkyboxFt = "rbxassetid://433274131", SkyboxLf = "rbxassetid://433274370", SkyboxRt = "rbxassetid://433274429", SkyboxUp = "rbxassetid://433274285", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["purple clouds"] = { SkyboxBk = "rbxassetid://570557514", SkyboxDn = "rbxassetid://570557775", SkyboxFt = "rbxassetid://570557559", SkyboxLf = "rbxassetid://570557620", SkyboxRt = "rbxassetid://570557672", SkyboxUp = "rbxassetid://570557727", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["purple mountains"] = { SkyboxBk = "rbxassetid://17901353811", SkyboxDn = "rbxassetid://17901366771", SkyboxFt = "rbxassetid://17901356262", SkyboxLf = "rbxassetid://17901359687", SkyboxRt = "rbxassetid://17901362326", SkyboxUp = "rbxassetid://17901365106", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["purple night"] = { SkyboxBk = "rbxassetid://5260808177", SkyboxDn = "rbxassetid://5260653793", SkyboxFt = "rbxassetid://5260817288", SkyboxLf = "rbxassetid://5260800833", SkyboxRt = "rbxassetid://5260800833", SkyboxUp = "rbxassetid://5084576400", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["purple planet"] = { SkyboxBk = "rbxassetid://16262356578", SkyboxDn = "rbxassetid://16262358026", SkyboxFt = "rbxassetid://16262360469", SkyboxLf = "rbxassetid://16262362003", SkyboxRt = "rbxassetid://16262363873", SkyboxUp = "rbxassetid://16262366016", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["purple space"] = { SkyboxBk = "rbxassetid://15983968922", SkyboxDn = "rbxassetid://15983966825", SkyboxFt = "rbxassetid://5260817288", SkyboxLf = "rbxassetid://15983967420", SkyboxRt = "rbxassetid://15983966246", SkyboxUp = "rbxassetid://15983964246", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["realistic"] = { SkyboxBk = "rbxassetid://402559900", SkyboxDn = "rbxassetid://402559927", SkyboxFt = "rbxassetid://402559953", SkyboxLf = "rbxassetid://402559983", SkyboxRt = "rbxassetid://402560019", SkyboxUp = "rbxassetid://402560052", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0 },
		["red night"] = { SkyboxBk = "rbxassetid://401664839", SkyboxDn = "rbxassetid://401664862", SkyboxFt = "rbxassetid://401664960", SkyboxLf = "rbxassetid://401664881", SkyboxRt = "rbxassetid://401664901", SkyboxUp = "rbxassetid://401664936", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["retro"] = { SkyboxBk = "rbxassetid://16642396302", SkyboxDn = "rbxassetid://16642397027", SkyboxFt = "rbxassetid://16642398372", SkyboxLf = "rbxassetid://16642399309", SkyboxRt = "rbxassetid://16642400745", SkyboxUp = "rbxassetid://16642401907", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0 },
		["space"] = { SkyboxBk = "rbxassetid://166509999", SkyboxDn = "rbxassetid://166510057", SkyboxFt = "rbxassetid://166510116", SkyboxLf = "rbxassetid://166510092", SkyboxRt = "rbxassetid://166510131", SkyboxUp = "rbxassetid://166510114", StarCount = 3000, SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://6444320592" },
		["space 2"] = { SkyboxBk = "rbxassetid://11844076072", SkyboxDn = "rbxassetid://11844069700", SkyboxFt = "rbxassetid://11844067209", SkyboxLf = "rbxassetid://11844063543", SkyboxRt = "rbxassetid://11844058446", SkyboxUp = "rbxassetid://11844053742", StarCount = 3000, SunAngularSize = 11, MoonAngularSize = 20, MoonTextureId = "rbxassetid://11844121592" },
		["storm"] = { SkyboxBk = "rbxassetid://1618912481", SkyboxDn = "rbxassetid://1618913943", SkyboxFt = "rbxassetid://1618913244", SkyboxLf = "rbxassetid://1618912849", SkyboxRt = "rbxassetid://1618911568", SkyboxUp = "rbxassetid://1618913654", SunAngularSize = 0, MoonAngularSize = 0, MoonTextureId = "rbxassetid://1075087760" },
		["valentines"] = { SkyboxBk = "rbxassetid://11427769401", SkyboxDn = "rbxassetid://11427770685", SkyboxFt = "rbxassetid://11427769401", SkyboxLf = "rbxassetid://11427769401", SkyboxRt = "rbxassetid://11427769401", SkyboxUp = "rbxassetid://11427771954", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 0 },
		["winter"] = { SkyboxBk = "rbxassetid://155657655", SkyboxDn = "rbxassetid://155674246", SkyboxFt = "rbxassetid://155657609", SkyboxLf = "rbxassetid://155657671", SkyboxRt = "rbxassetid://155657619", SkyboxUp = "rbxassetid://155674931", StarCount = 3000, SunAngularSize = 21, MoonAngularSize = 11, MoonTextureId = "rbxassetid://6444320592" },
	}

	local skyPresetList = {}
	for k in pairs(skyPresets) do
		table.insert(skyPresetList, k)
	end
	table.sort(skyPresetList)

	local cfg = {
		orbitHeight = 100,
		flySpeed = 100,
		nextbotRange = 100,
		eventInterval = 0.08,
		clockTime = 12,
		skyPreset = skyPresetList[1] or "aesthetic",
	}

	local isComputer = false
	local deviceValueText = "mobile"
	pcall(function()
		local touch = UserInputService.TouchEnabled
		local kb = UserInputService.KeyboardEnabled
		local mouse = UserInputService.MouseEnabled
		isComputer = (kb and mouse) or (not touch)
		if isComputer then
			local hasBattery = false
			pcall(function()
				local okB, bState = pcall(function()
					return UserInputService:GetBatteryState()
				end)
				if okB and bState and bState ~= Enum.BatteryState.Unknown then
					hasBattery = true
				end
			end)
			deviceValueText = hasBattery and "laptop" or "pc"
		else
			deviceValueText = "mobile"
		end
	end)

	local state = {
		alive = true,
		cleaning = false,
		nc = false,
		orbit = false,
		fly = false,
		token = false,
		antiAfk = false,
		antiBot = false,
		safeDownTp = false,
		lastSafeDownTpClock = -math.huge,
		wasDownedAttr = false,
		streakGuard = false,
		streakLockedThisCycle = false,
		ragdollSignalFlag = false,
		wasRagdollState = false,
		lastFiredMap = nil,
		lastFireClock = -math.huge,
		lastCycleKey = nil,
		unlockAll = false,
		headless = false,
		korblox = false,
		hideLogo = false,
		timeChanges = false,
		savedClockTime = nil,
		skyboxOn = false,
		skyInst = nil,
		skyCreated = false,
		skyOrig = {},
		fullBright = false,
		invisWalls = false,
		spawn = false,
		spawnCF = nil,
		savedCF = nil,
		orbitBasePos = nil,
		orbitCenter = nil,
		orbitAngle = 0,
		baseGravity = workspace.Gravity,
		savedLighting = nil,
		eventClock = 0,
		botClock = 0,
		skipInter = false,
		twoMinutesTime = false,
		skipVote = false,
		specialRound = nil,
		roundClock = 0,
		roundPhase = nil,
		roundCmdSent = false,
		specialSent = false,
		lastRoundStatus = nil,
		twoMinCmdSent = false,
		lastRoundAttempt = -math.huge,
	}

	local conns = {}
	local noclipParts = {}
	local wallOriginals = {}
	local wallConns = {}
	local keybinds = {}
	local listeningBindKey = nil
	local listeningBindCallback = nil
	local notifyFeature = nil
	local showFeatureNotif = nil

	local function track(signal, fn)
		if not signal then return nil end
		local c = signal:Connect(fn)
		table.insert(conns, c)
		return c
	end

	local function getRoot()
		local c = player.Character
		return c and c:FindFirstChild("HumanoidRootPart")
	end

	local function getHum()
		local c = player.Character
		return c and c:FindFirstChildOfClass("Humanoid")
	end

	local function isInGame()
		local char = player.Character
		if not char or not char.Parent or not char:IsDescendantOf(workspace) then
			return false
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hrp or not hum or hum.Health <= 0 then
			return false
		end
		return true
	end

	local function formatKeyCode(kc)
		if not kc then return "..." end
		local name = tostring(kc.Name):gsub("^KeyCode%.", "")
		if name == "LeftShift" or name == "RightShift" then return "SHIFT" end
		if name == "LeftControl" or name == "RightControl" then return "CTRL" end
		if name == "LeftAlt" or name == "RightAlt" then return "ALT" end
		if #name > 6 then
			return string.sub(name, 1, 6)
		end
		return string.upper(name)
	end

	local function zeroVel(r, cf)
		if not r then return end
		pcall(function()
			r.AssemblyLinearVelocity = Vector3.zero
			r.AssemblyAngularVelocity = Vector3.zero
			if cf then
				r.CFrame = cf
			end
		end)
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "NV_UI"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.DisplayOrder = 999999
	gui.Parent = parentGui

	local notifContainer = Instance.new("Frame")
	notifContainer.Name = "TopRightNotifContainer"
	notifContainer.BackgroundTransparency = 1
	notifContainer.BorderSizePixel = 0
	notifContainer.ZIndex = 50
	notifContainer.Parent = gui

	local function repositionNotifContainer()
		local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local w = 152
		local h = 92
		local marginX = isComputer and 10 or 8
		local marginY = isComputer and 10 or 8
		notifContainer.Size = UDim2.fromOffset(w, h)
		notifContainer.Position = UDim2.fromOffset(math.max(4, vp.X - w - marginX), marginY)
	end
	repositionNotifContainer()
	if camera then
		track(camera:GetPropertyChangedSignal("ViewportSize"), repositionNotifContainer)
	end

	local notifListLayout = Instance.new("UIListLayout")
	notifListLayout.Padding = UDim.new(0, 4)
	notifListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	notifListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
	notifListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	notifListLayout.Parent = notifContainer

	local notifOrder = 0
	notifyFeature = function(titleText, stateText, isOn)
		if not state.alive or state.cleaning or not notifContainer or not notifContainer.Parent then return end
		repositionNotifContainer()
		notifOrder += 1

		local card = Instance.new("Frame")
		card.LayoutOrder = notifOrder
		card.Size = UDim2.fromOffset(152, 24)
		card.BackgroundColor3 = COL_BG_DARK
		card.BackgroundTransparency = 0.08
		card.BorderSizePixel = 0
		card.ZIndex = 51
		card.Parent = notifContainer
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 5)

		local accent = Instance.new("Frame")
		accent.Size = UDim2.fromOffset(3, 14)
		accent.Position = UDim2.fromOffset(5, 5)
		accent.BackgroundColor3 = (isOn == nil) and COL_RED_SOFT or (isOn and COL_RED_ACTIVE or COL_TOGGLE_OFF)
		accent.BorderSizePixel = 0
		accent.ZIndex = 52
		accent.Parent = card
		Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

		local nameLbl = Instance.new("TextLabel")
		nameLbl.Size = UDim2.new(1, -46, 1, 0)
		nameLbl.Position = UDim2.fromOffset(12, 0)
		nameLbl.BackgroundTransparency = 1
		nameLbl.Text = tostring(titleText or "")
		nameLbl.TextColor3 = COL_WHITE_SOFT
		nameLbl.TextStrokeTransparency = 1
		nameLbl.TextXAlignment = Enum.TextXAlignment.Left
		nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		nameLbl.Font = Enum.Font.GothamBold
		nameLbl.TextSize = 9.5
		nameLbl.ZIndex = 52
		nameLbl.Parent = card

		if stateText and tostring(stateText) ~= "" then
			local stLbl = Instance.new("TextLabel")
			stLbl.Size = UDim2.new(0, 32, 1, 0)
			stLbl.Position = UDim2.new(1, -36, 0, 0)
			stLbl.BackgroundTransparency = 1
			stLbl.Text = tostring(stateText)
			stLbl.TextColor3 = (isOn == nil) and COL_RED_SOFT or (isOn and COL_RED_SOFT or COL_PLACEHOLDER)
			stLbl.TextStrokeTransparency = 1
			stLbl.TextXAlignment = Enum.TextXAlignment.Right
			stLbl.Font = Enum.Font.GothamBlack
			stLbl.TextSize = 9
			stLbl.ZIndex = 52
			stLbl.Parent = card
		end

		task.delay(0.8, function()
			if not card or not card.Parent then return end
			pcall(function()
				for _, d in ipairs(card:GetDescendants()) do
					if d:IsA("TextLabel") then
						TweenService:Create(d, TweenInfo.new(0.12), { TextTransparency = 1 }):Play()
					elseif d:IsA("Frame") then
						TweenService:Create(d, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
					end
				end
				TweenService:Create(card, TweenInfo.new(0.12), { BackgroundTransparency = 1 }):Play()
			end)
			task.wait(0.12)
			pcall(function() card:Destroy() end)
		end)
	end

	showFeatureNotif = function(titleText, isOn)
		if type(notifyFeature) == "function" then
			if type(isOn) == "boolean" then
				notifyFeature(titleText, isOn and "ON" or "OFF", isOn)
			else
				notifyFeature(titleText, "", nil)
			end
		end
	end

	local win = Instance.new("Frame")
	win.Name = "MainWindow"
	win.AnchorPoint = Vector2.new(0.5, 0.5)
	win.Position = UDim2.fromScale(0.5, 0.54)
	win.Size = UDim2.fromOffset(520, 298)
	win.BackgroundColor3 = COL_BG_DARK
	win.BackgroundTransparency = 0.04
	win.BorderSizePixel = 0
	win.ClipsDescendants = true
	win.Active = true
	win.Visible = false
	win.ZIndex = 10
	win.Parent = gui
	Instance.new("UICorner", win).CornerRadius = UDim.new(0, 8)

	local LOGO_SIZE_X = 42
	local LOGO_SIZE_Y = 36
	local LOGO_MARGIN_X = 14
	local LOGO_MARGIN_Y = 14
	local LOGO_BG_TRANSPARENCY = 0.15
	local LOGO_TEXT_SIZE = 25
	local LOGO_TEXT_ROTATION = -20

	local hasSpawnedLogoOnce = false
	local savedLogoPos = nil

	local bubble = Instance.new("TextButton")
	bubble.Name = "BubbleNV"
	bubble.AnchorPoint = Vector2.new(0, 0)
	bubble.Size = UDim2.fromOffset(LOGO_SIZE_X, LOGO_SIZE_Y)
	bubble.Position = UDim2.fromOffset(LOGO_MARGIN_X, 600)
	bubble.BackgroundColor3 = COL_BG_DARK
	bubble.BackgroundTransparency = LOGO_BG_TRANSPARENCY
	bubble.BorderSizePixel = 0
	bubble.Text = ""
	bubble.AutoButtonColor = false
	bubble.Active = true
	bubble.Visible = true
	bubble.ZIndex = 20
	bubble.Parent = gui

	local bubbleCorner = Instance.new("UICorner")
	bubbleCorner.CornerRadius = UDim.new(0, 8)
	bubbleCorner.Parent = bubble

	local bubbleText = Instance.new("TextLabel")
	bubbleText.Name = "LogoText"
	bubbleText.AnchorPoint = Vector2.new(0.5, 0.5)
	bubbleText.Position = UDim2.fromScale(0.5, 0.5)
	bubbleText.Size = UDim2.fromScale(1, 1)
	bubbleText.BackgroundTransparency = 1
	bubbleText.Text = "NV"
	bubbleText.TextColor3 = COL_RED_SOFT
	bubbleText.TextStrokeTransparency = 1
	bubbleText.Font = Enum.Font.GothamBlack
	bubbleText.TextSize = LOGO_TEXT_SIZE
	bubbleText.Rotation = LOGO_TEXT_ROTATION
	bubbleText.ZIndex = 21
	bubbleText.Parent = bubble

	local bubbleDot = Instance.new("Frame")
	bubbleDot.Name = "LogoDot"
	bubbleDot.AnchorPoint = Vector2.new(0.5, 0.5)
	bubbleDot.Position = UDim2.fromScale(0.5, 0.5)
	bubbleDot.Size = UDim2.fromOffset(7, 7)
	bubbleDot.BackgroundColor3 = COL_BLACK_DOT
	bubbleDot.BackgroundTransparency = 0
	bubbleDot.BorderSizePixel = 0
	bubbleDot.Visible = false
	bubbleDot.ZIndex = 21
	bubbleDot.Parent = bubble
	Instance.new("UICorner", bubbleDot).CornerRadius = UDim.new(1, 0)

	local function applyLogoPosition(forceSpawnBottomLeft)
		local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
		bubble.AnchorPoint = Vector2.new(0, 0)
		bubble.Size = UDim2.fromOffset(LOGO_SIZE_X, LOGO_SIZE_Y)
		bubbleCorner.CornerRadius = UDim.new(0, 8)
		bubbleText.TextSize = LOGO_TEXT_SIZE
		bubbleText.Rotation = LOGO_TEXT_ROTATION

		if forceSpawnBottomLeft or not hasSpawnedLogoOnce or not savedLogoPos then
			hasSpawnedLogoOnce = true
			local sx = LOGO_MARGIN_X
			local sy = math.max(4, vp.Y - LOGO_SIZE_Y - LOGO_MARGIN_Y)
			savedLogoPos = Vector2.new(sx, sy)
			bubble.Position = UDim2.fromOffset(sx, sy)
		else
			local nx = math.clamp(savedLogoPos.X, 4, math.max(4, vp.X - LOGO_SIZE_X - 4))
			local ny = math.clamp(savedLogoPos.Y, 4, math.max(4, vp.Y - LOGO_SIZE_Y - 4))
			savedLogoPos = Vector2.new(nx, ny)
			bubble.Position = UDim2.fromOffset(nx, ny)
		end
	end

	applyLogoPosition(true)
	if camera then
		track(camera:GetPropertyChangedSignal("ViewportSize"), function()
			if not bubble.Parent then return end
			applyLogoPosition(false)
		end)
	end

	local syncAllSwitches = nil
	local selectCategory = nil
	local firstOpenDone = false
	local activeCategory = "Info"

	local function applyLogoVisibility()
		if state.cleaning or not state.alive then
			if bubble then
				bubble.Visible = false
				bubble.Active = false
			end
			return
		end
		if not bubble or not bubble.Parent then return end
		if win and win.Visible then
			bubble.Visible = false
			return
		end

		bubble.Size = UDim2.fromOffset(LOGO_SIZE_X, LOGO_SIZE_Y)
		bubbleCorner.CornerRadius = UDim.new(0, 8)
		bubbleText.TextSize = LOGO_TEXT_SIZE
		bubbleText.Rotation = LOGO_TEXT_ROTATION

		if isComputer then
			if state.hideLogo then
				bubble.Visible = false
			else
				bubble.Visible = true
				bubble.BackgroundColor3 = COL_BG_DARK
				bubble.BackgroundTransparency = LOGO_BG_TRANSPARENCY
				bubbleText.Visible = true
				bubbleDot.Visible = false
			end
			return
		end

		if state.hideLogo then
			bubble.Visible = true
			bubble.BackgroundTransparency = 1
			bubbleText.Visible = false
			bubbleDot.Visible = true
		else
			bubble.Visible = true
			bubble.BackgroundColor3 = COL_BG_DARK
			bubble.BackgroundTransparency = LOGO_BG_TRANSPARENCY
			bubbleText.Visible = true
			bubbleDot.Visible = false
		end
	end

	-- Headless & Korblox Visual
	local KORBLOX_MESH = "rbxassetid://101851696"
	local KORBLOX_TEXTURE = "rbxassetid://101851254"
	local visualRigs = {}
	local origTransp = setmetatable({}, { __mode = "k" })
	local legStash = setmetatable({}, { __mode = "k" })
	local renderStepBound = false

	local function setVisualTransp(inst, v)
		if not inst or not inst.Parent then return end
		if origTransp[inst] == nil then origTransp[inst] = inst.Transparency end
		if inst.Transparency ~= v then inst.Transparency = v end
	end

	local function applyHeadlessRig(rig)
		local head = rig:FindFirstChild("Head")
		if not (head and head:IsA("BasePart")) then return end
		setVisualTransp(head, 1)
		for _, v in ipairs(head:GetChildren()) do
			if v:IsA("Decal") or v:IsA("Texture") then setVisualTransp(v, 1) end
		end
	end

	local function restoreHeadlessAll()
		for inst, t in pairs(origTransp) do
			pcall(function() if inst and inst.Parent then inst.Transparency = t end end)
			origTransp[inst] = nil
		end
	end

	local function applyKorbloxRig(rig)
		if not (rig:FindFirstChild("Head") and rig:FindFirstChild("Torso")) then return end
		local leg = rig:FindFirstChild("Right Leg")
		if not (leg and leg:IsA("BasePart")) then return end
		legStash[leg] = legStash[leg] or {}
		for _, c in ipairs(leg:GetChildren()) do
			if (c:IsA("SpecialMesh") and c.Name ~= "KorbloxMesh") or c:IsA("CharacterMesh") then
				c.Parent = nil
				table.insert(legStash[leg], c)
			end
		end
		local mesh = leg:FindFirstChild("KorbloxMesh")
		if not mesh then
			mesh = Instance.new("SpecialMesh")
			mesh.Name = "KorbloxMesh"
			mesh.MeshType = Enum.MeshType.FileMesh
			mesh.Parent = leg
		end
		if mesh.MeshId ~= KORBLOX_MESH then mesh.MeshId = KORBLOX_MESH end
		if mesh.TextureId ~= KORBLOX_TEXTURE then mesh.TextureId = KORBLOX_TEXTURE end
		mesh.Scale = Vector3.new(1, 1, 1)
	end

	local function restoreKorbloxAll()
		for leg, list in pairs(legStash) do
			pcall(function()
				if leg and leg.Parent then
					local k = leg:FindFirstChild("KorbloxMesh")
					if k then k:Destroy() end
					for _, m in ipairs(list) do m.Parent = leg end
				end
			end)
			legStash[leg] = nil
		end
	end

	local function scanVisualRigs()
		for _, o in ipairs(workspace:GetDescendants()) do
			if o:IsA("Model") and o.Name == player.Name then visualRigs[o] = true end
		end
	end

	local function syncVisualRenderStep()
		local needStep = state.alive and not state.cleaning and (state.headless or state.korblox)
		if needStep and not renderStepBound then
			scanVisualRigs()
			pcall(function()
				RunService:BindToRenderStep("NV_HeadlessKorblox", 2000, function()
					if not state.alive or state.cleaning then return end
					pcall(function()
						for rig in pairs(visualRigs) do
							if not rig:IsDescendantOf(workspace) then
								visualRigs[rig] = nil
							else
								if state.headless then applyHeadlessRig(rig) end
								if state.korblox then applyKorbloxRig(rig) end
							end
						end
					end)
				end)
				renderStepBound = true
			end)
		elseif not needStep and renderStepBound then
			pcall(function() RunService:UnbindFromRenderStep("NV_HeadlessKorblox") end)
			renderStepBound = false
		end
	end

	local function setHeadless(on)
		state.headless = (on == true)
		if state.headless then syncVisualRenderStep() else restoreHeadlessAll(); syncVisualRenderStep() end
	end

	local function setKorblox(on)
		state.korblox = (on == true)
		if state.korblox then syncVisualRenderStep() else restoreKorbloxAll(); syncVisualRenderStep() end
	end

	track(workspace.DescendantAdded, function(o)
		if state.alive and not state.cleaning and o:IsA("Model") and o.Name == player.Name then
			visualRigs[o] = true
		end
	end)

	local function getStateVal(key)
		if not serverState then return nil end
		local ok, val = pcall(function() return serverState:Get(key) end)
		return ok and val or nil
	end

	local function fireAdminCmd(cmdText)
		if type(cmdText) ~= "string" or cmdText == "" then return false end
		local fired = false
		if vipCmdRemote and vipCmdRemote:IsA("RemoteEvent") then
			if pcall(function() vipCmdRemote:FireServer(cmdText) end) then fired = true end
		end
		if not fired and adminCmdRemote and adminCmdRemote:IsA("RemoteEvent") then
			if pcall(function() adminCmdRemote:FireServer(cmdText) end) then fired = true end
		end
		if not fired then
			for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
				if d:IsA("RemoteEvent") and (string.find(string.lower(d.Name), "vipcommand", 1, true) or string.find(string.lower(d.Name), "command", 1, true)) then
					if pcall(function() d:FireServer(cmdText) end) then
						fired = true
						break
					end
				end
			end
		end
		return fired
	end

	local function resolveTargetMapName()
		local mapObj = workspace:FindFirstChild("Map")
		local raw = mapObj and mapObj:GetAttribute("MapName")
		if type(raw) == "string" and raw ~= "" then return raw end
		if mapObj and type(mapObj.Name) == "string" and mapObj.Name ~= "" and mapObj.Name ~= "Map" then
			return mapObj.Name
		end
		local stateMap = getStateVal("MapName") or getStateVal("CurrentMap")
		if type(stateMap) == "string" and stateMap ~= "" then return stateMap end
		return "AridRuins"
	end

	local triggerTags = { ["Ragdolling"] = true, ["Downed"] = true }
	local function hasRagdollOrDownPayload(args)
		for i = 1, select("#", args) do
			local item = select(i, args)
			if type(item) == "string" and triggerTags[item] then return true end
			if type(item) == "table" then
				for _, v in pairs(item) do
					if type(v) == "string" and triggerTags[v] then return true end
				end
			end
		end
		return false
	end

	local function hasDownPayload(args)
		for i = 1, select("#", args) do
			local item = select(i, args)
			if type(item) == "string" and item == "Downed" then return true end
			if type(item) == "table" then
				for _, v in pairs(item) do
					if type(v) == "string" and v == "Downed" then return true end
				end
			end
		end
		return false
	end

	local function collectNextbotRoots()
		local roots = {}
		local playersFolder = workspace:FindFirstChild("Players")
		if playersFolder then
			for _, entity in ipairs(playersFolder:GetChildren()) do
				if entity:GetAttribute("AI") == true then
					local hrp = entity:FindFirstChild("HumanoidRootPart") or entity:FindFirstChildWhichIsA("BasePart")
					if hrp then table.insert(roots, hrp) end
				end
			end
		end
		return roots
	end

	local function findSafestPlayerRoot()
		local myRoot = getRoot()
		local botRoots = collectNextbotRoots()
		local bestRoot, bestScore = nil, -math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local c = p.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				local h = c and c:FindFirstChildOfClass("Humanoid")
				local isDown = (c and c:GetAttribute("Downed") == true) or (p:GetAttribute("Downed") == true)
				if r and (not h or h.Health > 0) and not isDown then
					local score = 0
					if #botRoots > 0 then
						local minBotDist = math.huge
						for _, br in ipairs(botRoots) do
							local d = (r.Position - br.Position).Magnitude
							if d < minBotDist then minBotDist = d end
						end
						score = minBotDist
					elseif myRoot then
						score = (r.Position - myRoot.Position).Magnitude
					end
					if score > bestScore then
						bestScore = score
						bestRoot = r
					end
				end
			end
		end
		return bestRoot
	end

	local function triggerSafeDownTpNow()
		if not state.alive or state.cleaning or not state.safeDownTp then return false end
		if os.clock() - state.lastSafeDownTpClock < 1.5 then return false end
		local myRoot = getRoot()
		local targetRoot = findSafestPlayerRoot()
		if not myRoot or not targetRoot then return false end
		state.lastSafeDownTpClock = os.clock()
		zeroVel(myRoot, targetRoot.CFrame * CFrame.new(0, 2.5, -3.5))
		return true
	end

	local function triggerStreakGuardNow(reason)
		if not state.alive or state.cleaning or not state.streakGuard then return false end
		if state.streakLockedThisCycle then return false end
		if getStateVal("MapLoading") == true then return false end
		if os.clock() - state.lastFireClock < 2.5 then return false end

		local targetMap = resolveTargetMapName()
		if type(targetMap) ~= "string" or targetMap == "" then return false end

		state.lastFireClock = os.clock()
		local okSent = fireAdminCmd("!map " .. targetMap)
		if okSent then
			state.streakLockedThisCycle = true
			state.ragdollSignalFlag = false
			state.lastFiredMap = targetMap
			if type(notifyFeature) == "function" then
				notifyFeature("streak guard", "GUARD", true)
			end
			return true
		else
			if type(notifyFeature) == "function" then
				notifyFeature("sg: no cmd", "FAIL", false)
			end
			return false
		end
	end

	local function checkCharacterRagdollOrDown()
		local char = player.Character
		local hum = getHum()
		if char then
			if char:GetAttribute("Ragdolling") == true or char:GetAttribute("Downed") == true or char:GetAttribute("IsDowned") == true then
				return true
			end
		end
		if player then
			if player:GetAttribute("Ragdolling") == true or player:GetAttribute("Downed") == true or player:GetAttribute("IsDowned") == true then
				return true
			end
		end
		if hum and hum.Health > 0 and not state.fly and not state.orbit then
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.Physics then
				return true
			end
		end
		return false
	end

	if charDataRemote and charDataRemote:IsA("RemoteEvent") then
		track(charDataRemote.OnClientEvent, function(...)
			if not state.alive or state.cleaning then return end
			if hasDownPayload(...) and state.safeDownTp then triggerSafeDownTpNow() end
			if hasRagdollOrDownPayload(...) then
				state.ragdollSignalFlag = true
				if state.streakGuard then triggerStreakGuardNow("remote") end
			end
		end)
	end

	-- ==========================================
	-- UNLOCK ALL COSMETICS & EMOTES 
	-- ON   = semua cosmetic/emote bisa di-equip (visual lokal)
	-- OFF  = semua visual palsu hilang, pilihan equip TETAP DISIMPAN
	--        (muncul lagi saat ON)
	-- CLOSE = semua pilihan dihapus (reset total)
	-- ==========================================
	local unlockAllApi = nil
	local unlockFailCount = 0
	local unlockWant = false
	local unlockWorking = false

	local function unlockTableIfFrozen(tbl)
		if type(tbl) ~= "table" then return end
		if type(setreadonly) == "function" then
			pcall(setreadonly, tbl, false)
		end
	end

	-- ==========================================
	-- LOADER MODUL AMAN (tidak memicu load pertama dari executor)
	-- ==========================================
	local function pathInstance(...)
		local cur = ReplicatedStorage
		for _, n in ipairs({ ... }) do
			cur = cur and cur:FindFirstChild(n)
		end
		return cur
	end

	local function isModuleLoaded(inst)
		if type(getloadedmodules) ~= "function" then return nil end
		local ok, list = pcall(getloadedmodules)
		if not ok or type(list) ~= "table" then return nil end
		for _, m in ipairs(list) do
			if m == inst then return true end
		end
		return false
	end

	local function hasFns(t, keys)
		for _, k in ipairs(keys) do
			local okR, v = pcall(rawget, t, k)
			if not okR or type(v) ~= "function" then return false end
		end
		return true
	end

	local function looksLikeSingleton(t)
		local ok, r = pcall(function() return t:GetCharacters() end)
		return ok and type(r) == "table"
	end

	local function resolveCore()
		local specs = {
			Registry = { path = { "Items", "Registry" }, keys = { "GetConfig", "GetCount" } },
			Skins = { path = { "Items", "Skins" }, keys = { "IsSkin", "BaseOf" } },
			Inv = { path = { "Client", "Services", "UserData", "Inventory" }, keys = { "Owns", "OwnedIds", "GetEquipped", "ObserveSlot" } },
			CharacterService = { path = { "Services", "Asset", "CharacterService" }, keys = { "GetLocalCharacter", "GetCharacters" } },
		}
		local mods = {}
		local canCheck = (type(getloadedmodules) == "function") or (type(getgc) == "function")

		-- cara 1: modul yang SUDAH dimuat game (require hanya mengambil cache)
		for name, sp in pairs(specs) do
			local inst = pathInstance(table.unpack(sp.path))
			if inst and inst:IsA("ModuleScript") and isModuleLoaded(inst) == true then
				local ok, res = pcall(require, inst)
				if ok and type(res) == "table" then mods[name] = res end
			end
		end

		-- cara 2: cari langsung di memori
		if type(getgc) == "function" then
			local missing = false
			for name in pairs(specs) do
				if not mods[name] then missing = true break end
			end
			if missing or not mods.CharRegistry then
				local okG, gc = pcall(getgc, true)
				if okG and type(gc) == "table" then
					for name, sp in pairs(specs) do
						if not mods[name] then
							for _, v in ipairs(gc) do
								if type(v) == "table" and hasFns(v, sp.keys) then
									if name ~= "CharacterService" or looksLikeSingleton(v) then
										mods[name] = v
										break
									end
								end
							end
						end
					end
					-- DataRegistry: ambil kelasnya lewat karakter lokal
					if mods.CharacterService and not mods.CharRegistry then
						local okL, lc = pcall(function() return mods.CharacterService:GetLocalCharacter() end)
						local reg = okL and lc and lc.DataRegistry
						local mt = reg and getmetatable(reg)
						if type(mt) == "table" then
							local idx = rawget(mt, "__index")
							if type(idx) == "table" and type(idx.SetTerm) == "function" then
								mods.CharRegistry = idx
							elseif type(rawget(mt, "SetTerm")) == "function" then
								mods.CharRegistry = mt
							end
						end
					end
					if not mods.CharRegistry then
						for _, v in ipairs(gc) do
							if type(v) == "table" and hasFns(v, { "SetTerm", "new" }) then
								mods.CharRegistry = v
								break
							end
						end
					end
				end
			end
		end

		-- cadangan terakhir: executor tanpa getloadedmodules & getgc -> require biasa
		if not canCheck then
			local function coldReq(...)
				local inst = pathInstance(...)
				if inst and inst:IsA("ModuleScript") then
					local ok, res = pcall(require, inst)
					if ok then return res end
				end
			end
			mods.Registry = mods.Registry or coldReq("Items", "Registry")
			mods.Skins = mods.Skins or coldReq("Items", "Skins")
			mods.Inv = mods.Inv or coldReq("Client", "Services", "UserData", "Inventory")
			mods.CharacterService = mods.CharacterService or coldReq("Services", "Asset", "CharacterService")
			mods.CharRegistry = mods.CharRegistry or coldReq("Objects", "Game", "Character", "DataRegistry")
		end

		if mods.Registry and mods.Inv and mods.CharacterService and mods.CharRegistry then
			return mods
		end
		return nil, mods
	end

	local function buildUnlockAll()
		local mods, partial
		for attempt = 1, 8 do
			mods, partial = resolveCore()
			if mods then break end
			if not state.alive or state.cleaning then return nil end
			task.wait(1) -- tunggu game selesai memuat modulnya
		end

		if not mods then
			partial = partial or {}
			warn("[NV-VIP] UnlockAll modul belum tersedia:",
				"Registry=", tostring(partial.Registry ~= nil),
				"Inv=", tostring(partial.Inv ~= nil),
				"CharacterService=", tostring(partial.CharacterService ~= nil),
				"CharRegistry=", tostring(partial.CharRegistry ~= nil)
			)
			return nil
		end

		local Registry, Skins, Inv = mods.Registry, mods.Skins, mods.Inv
		local CharacterService, CharRegistry = mods.CharacterService, mods.CharRegistry

		local EquipRemote, SwapRemote, SetSkinRemote, TaskRemote
		pcall(function()
			local rem = ReplicatedStorage:FindFirstChild("Shared")
				and ReplicatedStorage.Shared:FindFirstChild("UserData")
				and ReplicatedStorage.Shared.UserData:FindFirstChild("Remotes")
			if rem then
				EquipRemote = rem:FindFirstChild("Equip")
				SwapRemote = rem:FindFirstChild("SwapSlots")
				SetSkinRemote = rem:FindFirstChild("SetSkin")
			end
			local remotesRoot = ReplicatedStorage:FindFirstChild("Remotes")
			local charRem = remotesRoot and remotesRoot:FindFirstChild("Character")
			if charRem then
				TaskRemote = charRem:FindFirstChild("CharacterTask")
			end
		end)

		local running = true
		local enabled = false
		local origSetTerm = nil
		local fakeEmote = nil
		local lastEmoteSetClock = 0
		local lastRealCarried = nil
		local restorers = {}

		local function hookFn(tbl, name, replacement)
			if type(tbl) ~= "table" then return nil end
			local fn = tbl[name]
			if type(fn) ~= "function" then return nil end
			if type(hookfunction) == "function" then
				local ok, old = pcall(hookfunction, fn, replacement)
				if ok and type(old) == "function" then
					return old
				end
			end
			unlockTableIfFrozen(tbl)
			local ok = pcall(function() tbl[name] = replacement end)
			if ok and tbl[name] == replacement then
				restorers[#restorers + 1] = function()
					pcall(function()
						unlockTableIfFrozen(tbl)
						tbl[name] = fn
					end)
				end
				return fn
			end
			return nil
		end

		local function cloneTable(t)
			if type(t) ~= "table" then return t end
			local c = {}
			for k, v in pairs(t) do c[k] = v end
			return c
		end

		local function deepCopy(v, seen)
			if type(v) ~= "table" then return v end
			seen = seen or {}
			if seen[v] then return seen[v] end
			local c = {}
			seen[v] = c
			for k, x in pairs(v) do c[deepCopy(k, seen)] = deepCopy(x, seen) end
			return c
		end

		local function isActive()
			return enabled and running and state.alive and not state.cleaning
		end

		-- ---------- emote visual ----------
		local activeEmoteTrack = nil
		local function stopCustomEmoteTrack(aggressive)
			if activeEmoteTrack then
				pcall(function()
					activeEmoteTrack:Stop(0.1)
					activeEmoteTrack:Destroy()
				end)
				activeEmoteTrack = nil
			end
			if not aggressive then return end
			local hum = getHum()
			if hum then
				pcall(function()
					local animator = hum:FindFirstChildOfClass("Animator")
					if animator then
						for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
							if tr.Priority == Enum.AnimationPriority.Action and tr.Looped then
								tr:Stop(0.05)
								tr:Destroy()
							end
						end
					end
				end)
			end
		end

		local function extractAnimId(conf)
			if type(conf) ~= "table" then return nil end

			local function normalizeId(v)
				if type(v) == "number" then
					return "rbxassetid://" .. tostring(v)
				elseif type(v) == "string" and v ~= "" then
					if string.find(v, "rbxassetid://", 1, true) or string.find(v, "http", 1, true) then
						return v
					elseif tonumber(v) then
						return "rbxassetid://" .. v
					end
				end
				return nil
			end

			local directCandidates = {
				conf.AnimationId,
				conf.AnimId,
				conf.EmoteAnimation,
				conf.StrideAnimation,
				conf.WalkAnimation,
				conf.EmoteInfo and conf.EmoteInfo.AnimationId,
				conf.EmoteInfo and conf.EmoteInfo.AnimId,
				conf.EmoteInfo and conf.EmoteInfo.Animation,
				conf.EmoteInfo and conf.EmoteInfo.StrideAnimation,
				conf.EmoteInfo and conf.EmoteInfo.WalkAnimation,
			}
			for _, v in ipairs(directCandidates) do
				local norm = normalizeId(v)
				if norm then return norm end
			end

			local containers = { conf, conf.EmoteInfo, conf.Animations }
			for _, tbl in ipairs(containers) do
				if type(tbl) == "table" then
					for k, v in pairs(tbl) do
						local lk = string.lower(tostring(k))
						if string.find(lk, "anim", 1, true) or string.find(lk, "stride", 1, true) or string.find(lk, "walk", 1, true) then
							local norm = normalizeId(v)
							if norm then return norm end
							if type(v) == "table" then
								for _, subV in pairs(v) do
									local subNorm = normalizeId(subV)
									if subNorm then return subNorm end
								end
							end
						end
					end
				end
			end

			return nil
		end

		local function playEmoteVisualFallback(id)
			stopCustomEmoteTrack()
			if not id or id == 0 then return end
			local okC, conf = pcall(Registry.GetConfig, id)
			local animId = okC and extractAnimId(conf) or nil
			if not animId then return end

			local hum = getHum()
			if not hum then return end
			local animator = hum:FindFirstChildOfClass("Animator")
			if not animator then
				pcall(function()
					animator = Instance.new("Animator")
					animator.Parent = hum
				end)
			end
			if not animator then return end

			pcall(function()
				local anim = Instance.new("Animation")
				anim.AnimationId = animId
				local tr = animator:LoadAnimation(anim)
				tr.Priority = Enum.AnimationPriority.Action
				tr.Looped = true
				tr:Play(0.05)
				activeEmoteTrack = tr
			end)
		end

		-- ---------- cache cosmetic ----------
		local COSMETIC_SLOT = {
			Cosmetic = true,
			Unusual = true,
			Character = true,
			Emote = true,
			CarryAnimation = true,
			Nametag = true,
		}

		local cache, allCosmetics = {}, {}
		local function isCosmetic(id)
			local c = cache[id]
			if c ~= nil then return c end
			local ok, conf = pcall(Registry.GetConfig, id)
			local r = false
			if ok and type(conf) == "table" then
				local st = conf.EquipInfo and conf.EquipInfo.SlotType
				r = (st ~= nil and COSMETIC_SLOT[st] == true) or conf.CosmeticInfo ~= nil or conf.EmoteInfo ~= nil
			end
			cache[id] = r
			return r
		end

		local skinCache = {}
		local function isSkinId(id)
			local c = skinCache[id]
			if c ~= nil then return c end
			if type(Skins) == "table" and type(Skins.IsSkin) == "function" then
				local ok, r = pcall(Skins.IsSkin, id)
				c = ok and r == true or false
			else
				c = false
			end
			skinCache[id] = c
			return c
		end

		local function getSkinBase(id)
			if type(Skins) == "table" and type(Skins.BaseOf) == "function" then
				local ok, base = pcall(Skins.BaseOf, id)
				if ok then return base end
			end
			return nil
		end

		local function slotTypeOf(id)
			local ok, conf = pcall(Registry.GetConfig, id)
			return ok and type(conf) == "table" and conf.EquipInfo and conf.EquipInfo.SlotType or nil
		end

		local function getSlotType(slot)
			if type(Inv.GetSlotType) == "function" then
				local ok, r = pcall(Inv.GetSlotType, slot)
				if ok then return r end
			end
			return nil
		end

		local slotOverlay, skinOverlay = {}, {}
		local slotObs, skinObs, loadoutObs = {}, {}, {}

		local orig = {}
		local function hookInv(name, fn, optional)
			local old = hookFn(Inv, name, fn)
			if not old then
				if optional then
					return
				end
				error("gagal hook Inv." .. name)
			end
			orig[name] = old
		end

		local function effective(slot)
			local o = slotOverlay[slot]
			if o == nil then return orig.GetEquipped and orig.GetEquipped(slot) or nil end
			if o == false then return nil end
			return o
		end

		local function effectiveSkin(base)
			local o = skinOverlay[base]
			if o == nil then return orig.GetSkin and orig.GetSkin(base) or nil end
			if o == false then return nil end
			return o
		end

		local refreshLocal

		local function pushObservers()
			for _, o in ipairs(slotObs) do pcall(o.push) end
			for _, o in ipairs(skinObs) do pcall(o.push) end
			if #loadoutObs > 0 and orig.GetLoadout then
				local okL, lo = pcall(orig.GetLoadout)
				for _, cb in ipairs(loadoutObs) do
					pcall(cb, okL and lo or nil)
				end
			end
		end

		local function fireAll()
			pushObservers()
			if refreshLocal then pcall(refreshLocal) end
		end

		local refreshQueued = false
		local function fireAllDeferred()
			if refreshQueued then return end
			refreshQueued = true
			task.defer(function()
				refreshQueued = false
				if running then pcall(fireAll) end
			end)
		end

		local okHooks, hookErr = pcall(function()
			hookInv("Owns", function(id)
				if isActive() and (isCosmetic(id) or isSkinId(id)) then return true end
				return orig.Owns and orig.Owns(id) or false
			end)
			hookInv("IsUnlocked", function(id)
				if isActive() and isCosmetic(id) then return true end
				return orig.IsUnlocked and orig.IsUnlocked(id) or false
			end)
			hookInv("OwnedIds", function()
				local list = orig.OwnedIds and orig.OwnedIds() or {}
				if not isActive() or type(list) ~= "table" then return list end
				list = cloneTable(list)
				local have = {}
				for _, id in ipairs(list) do have[id] = true end
				for _, id in ipairs(allCosmetics) do
					if not have[id] then list[#list + 1] = id end
				end
				table.sort(list)
				return list
			end)
			hookInv("GetOwnedBySlotType", function(slotType)
				local list = orig.GetOwnedBySlotType and orig.GetOwnedBySlotType(slotType) or {}
				if not isActive() or not COSMETIC_SLOT[slotType] or type(list) ~= "table" then return list end
				list = cloneTable(list)
				local have = {}
				for _, id in ipairs(list) do have[id] = true end
				for _, id in ipairs(allCosmetics) do
					if not have[id] and slotTypeOf(id) == slotType then
						list[#list + 1] = id
					end
				end
				return list
			end)
			hookInv("IsSlotAvailable", function(slot)
				if isActive() and COSMETIC_SLOT[getSlotType(slot)] then return true end
				return orig.IsSlotAvailable and orig.IsSlotAvailable(slot) or false
			end)
			hookInv("GetEquipped", function(slot)
				if not isActive() then return orig.GetEquipped and orig.GetEquipped(slot) or nil end
				return effective(slot)
			end)
			hookInv("GetLoadout", function()
				local r = orig.GetLoadout and orig.GetLoadout() or {}
				if not isActive() or type(r) ~= "table" then return r end
				r = cloneTable(r)
				for slot, v in pairs(slotOverlay) do
					r[slot] = v or nil
				end
				return r
			end)
			hookInv("IsEquipped", function(id)
				if not isActive() or next(slotOverlay) == nil then
					return orig.IsEquipped and orig.IsEquipped(id) or false
				end
				for slot, v in pairs(slotOverlay) do
					if v == id then return true, slot end
				end
				local r, slot = false, nil
				if orig.IsEquipped then
					r, slot = orig.IsEquipped(id)
				end
				if r and slot ~= nil and slotOverlay[slot] ~= nil then
					return false, nil
				end
				return r, slot
			end)
			hookInv("ObserveSlot", function(slot, cb)
				local entry = {
					push = function()
						if isActive() then
							cb(effective(slot))
						else
							cb(orig.GetEquipped and orig.GetEquipped(slot) or nil)
						end
					end,
				}
				local disc = orig.ObserveSlot and orig.ObserveSlot(slot, function() entry.push() end) or function() end
				slotObs[#slotObs + 1] = entry
				return function()
					pcall(disc)
					local i = table.find(slotObs, entry)
					if i then table.remove(slotObs, i) end
				end
			end)
			hookInv("ObserveLoadout", function(cb)
				local disc = orig.ObserveLoadout and orig.ObserveLoadout(cb) or function() end
				loadoutObs[#loadoutObs + 1] = cb
				return function()
					pcall(disc)
					local i = table.find(loadoutObs, cb)
					if i then table.remove(loadoutObs, i) end
				end
			end)
			hookInv("GetSkin", function(base)
				if not isActive() then return orig.GetSkin and orig.GetSkin(base) or nil end
				return effectiveSkin(base)
			end, true)
			hookInv("GetWornSkin", function(base)
				if not isActive() then return orig.GetWornSkin and orig.GetWornSkin(base) or nil end
				local o = skinOverlay[base]
				if o == nil then return orig.GetWornSkin and orig.GetWornSkin(base) or nil end
				if o == false then return nil end
				return o
			end, true)
			hookInv("ObserveSkin", function(base, cb)
				local entry = {
					push = function()
						if isActive() then
							cb(effectiveSkin(base))
						else
							cb(orig.GetSkin and orig.GetSkin(base) or nil)
						end
					end,
				}
				local disc = orig.ObserveSkin and orig.ObserveSkin(base, function() entry.push() end) or function() end
				skinObs[#skinObs + 1] = entry
				return function()
					pcall(disc)
					local i = table.find(skinObs, entry)
					if i then table.remove(skinObs, i) end
				end
			end, true)
		end)
		if not okHooks then
			warn("[NV-VIP] UnlockAll hookInv error:", tostring(hookErr))
			for _, fn in ipairs(restorers) do fn() end
			return nil
		end

		task.spawn(function()
			local total = 0
			pcall(function() total = Registry.GetCount() + 2000 end)
			for id = 1, total do
				if not running then return end
				if isCosmetic(id) then
					allCosmetics[#allCosmetics + 1] = id
				end
				if id % 250 == 0 then task.wait() end
			end
			if enabled and running then fireAllDeferred() end
		end)

		local function handleEquip(slot, id)
			if type(slot) ~= "string" or not COSMETIC_SLOT[getSlotType(slot)] then return false end
			if id == nil or id == 0 then
				if slotOverlay[slot] ~= nil then
					slotOverlay[slot] = false
					fireAllDeferred()
					return true
				end
				return false
			end
			local fake = isCosmetic(id) and not (orig.Owns and orig.Owns(id))
			local locked = not (orig.IsSlotAvailable and orig.IsSlotAvailable(slot))
			if fake or locked then
				slotOverlay[slot] = id
				fireAllDeferred()
				return true
			end
			if slotOverlay[slot] ~= nil then
				slotOverlay[slot] = nil
				fireAllDeferred()
			end
			return false
		end

		local function handleSwap(a, b)
			if a == nil or b == nil then return false end
			if slotOverlay[a] == nil and slotOverlay[b] == nil then return false end
			local ea, eb = effective(a), effective(b)
			slotOverlay[a] = eb == nil and false or eb
			slotOverlay[b] = ea == nil and false or ea
			fireAllDeferred()
			return true
		end

		local function handleSkin(base, skin)
			if base == nil then return false end
			if skin == nil or skin == 0 then
				if skinOverlay[base] ~= nil then
					skinOverlay[base] = false
					fireAllDeferred()
					return true
				end
				return false
			end
			if (isCosmetic(skin) or isSkinId(skin)) and not (orig.Owns and orig.Owns(skin)) then
				skinOverlay[base] = skin
				fireAllDeferred()
				return true
			end
			if skinOverlay[base] ~= nil then
				skinOverlay[base] = nil
				fireAllDeferred()
			end
			return false
		end

		local function setLocalEmote(id)
			lastEmoteSetClock = os.clock()
			local lc = CharacterService:GetLocalCharacter()
			if lc and lc.DataRegistry and origSetTerm then
				pcall(origSetTerm, lc.DataRegistry, "Emote", id)
			end
			if id == nil or id == 0 then
				stopCustomEmoteTrack()
			else
				playEmoteVisualFallback(id)
			end
		end

		local function handleEmoteTask(kind, id)
			if kind ~= "Emote" then return false end
			if id == nil or id == 0 then
				if fakeEmote then
					fakeEmote = nil
					task.defer(function()
						if running then pcall(setLocalEmote, 0) end
					end)
					return true
				end
				stopCustomEmoteTrack()
				return false
			end
			if type(id) == "number" and isCosmetic(id) and not (orig.Owns and orig.Owns(id)) then
				fakeEmote = id
				task.defer(function()
					if running and fakeEmote == id then pcall(setLocalEmote, id) end
				end)
				return true
			end
			return false
		end

		local function interceptRemoteFire(self, ...)
			if not running then return false end
			if not isActive() then
				if self == EquipRemote then
					local slot = ...
					if type(slot) == "string" then slotOverlay[slot] = nil end
				elseif self == SwapRemote then
					local a, b = ...
					if a ~= nil then slotOverlay[a] = nil end
					if b ~= nil then slotOverlay[b] = nil end
				elseif self == SetSkinRemote then
					local base = ...
					if base ~= nil then skinOverlay[base] = nil end
				end
				return false
			end
			if self == EquipRemote then
				return handleEquip(...)
			elseif self == SwapRemote then
				return handleSwap(...)
			elseif self == SetSkinRemote then
				return handleSkin(...)
			elseif self == TaskRemote then
				return handleEmoteTask(...)
			end
			return false
		end

		pcall(function()
			local depInst = ReplicatedStorage:FindFirstChild("Services")
				and ReplicatedStorage.Services:FindFirstChild("Items")
				and ReplicatedStorage.Services.Items:FindFirstChild("DeployableService")
			local DeployableService = depInst and depInst:IsA("ModuleScript") and require(depInst) or nil
			if type(DeployableService) == "table" and type(DeployableService.Build) == "function" then
				local myName = player.Name
				local origBuild
				origBuild = hookFn(DeployableService, "Build", function(self, model, itemId, skinId, upgrades, owner, ...)
					if isActive() and owner == myName then
						local o = skinOverlay[itemId]
						if o ~= nil then
							skinId = o or nil
						end
					end
					if type(origBuild) == "function" then
						return origBuild(self, model, itemId, skinId, upgrades, owner, ...)
					end
				end)
			end
		end)

		local WORN_SLOTS = { "CosmeticSlot_1", "CosmeticSlot_2", "UnusualSlot", "CharacterSlot" }
		local OVERRIDE_TERMS = { "Cosmetics", "Nametag", "Emotes", "CarryItem", "ToolSkins" }
		local IS_OVERRIDDEN = { Cosmetics = true, Nametag = true, Emotes = true, CarryItem = true, ToolSkins = true }
		local serverVal = setmetatable({}, { __mode = "k" })
		local touchedTerms = setmetatable({}, { __mode = "k" })
		local carryTouched = false

		local function emptyFor(term)
			if term == "Cosmetics" or term == "Emotes" or term == "ToolSkins" then return {} end
			if term == "CarryItem" then return 0 end
			return nil
		end

		local function getSV(reg)
			local sv = serverVal[reg]
			if not sv then
				sv = {}
				local okD, data = pcall(function() return reg.Data end)
				if okD and type(data) == "table" then
					for _, term in ipairs(OVERRIDE_TERMS) do
						sv[term] = deepCopy(data[term])
					end
				end
				serverVal[reg] = sv
			end
			return sv
		end

		local function markTouched(reg, term)
			local t = touchedTerms[reg]
			if not t then
				t = {}
				touchedTerms[reg] = t
			end
			t[term] = true
		end

		local function isTouched(reg, term)
			local t = touchedTerms[reg]
			return t ~= nil and t[term] == true
		end

		local function clearTouched(reg, term)
			local t = touchedTerms[reg]
			if t then t[term] = nil end
		end

		local function hasWornOverlay()
			for _, s in ipairs(WORN_SLOTS) do
				if slotOverlay[s] ~= nil then return true end
			end
			return false
		end

		local function wornList()
			local list = {}
			for _, s in ipairs(WORN_SLOTS) do
				local id = effective(s)
				if id then list[#list + 1] = id end
			end
			return list
		end

		local function hasEmoteOverlay()
			for i = 1, 12 do
				if slotOverlay["EmoteSlot_" .. i] ~= nil then return true end
			end
			return false
		end

		local function emoteList()
			local list = {}
			for i = 1, 12 do
				local id = effective("EmoteSlot_" .. i)
				if id then list[#list + 1] = { i, id } end
			end
			return list
		end

		local function toolSkinList(server)
			local list = {}
			if type(server) == "table" then
				for _, id in ipairs(server) do
					local base = getSkinBase(id)
					if not (base ~= nil and skinOverlay[base] ~= nil) then
						list[#list + 1] = id
					end
				end
			end
			for base, skin in pairs(skinOverlay) do
				if type(skin) == "number" and skin ~= base then
					list[#list + 1] = skin
				end
			end
			table.sort(list)
			return list
		end

		local function hasOverlayFor(term)
			if term == "ToolSkins" then return next(skinOverlay) ~= nil end
			if term == "Cosmetics" then return hasWornOverlay() end
			if term == "Emotes" then return hasEmoteOverlay() end
			if term == "Nametag" then return slotOverlay.NametagSlot ~= nil end
			if term == "CarryItem" then return slotOverlay.CarryAnimationSlot ~= nil end
			return false
		end

		local function desired(term, serverValue)
			if not isActive() then return serverValue end
			if term == "ToolSkins" and next(skinOverlay) ~= nil then return toolSkinList(serverValue) end
			if term == "Cosmetics" and hasWornOverlay() then return wornList() end
			if term == "Emotes" and hasEmoteOverlay() then return emoteList() end
			if term == "Nametag" and slotOverlay.NametagSlot ~= nil then return effective("NametagSlot") end
			if term == "CarryItem" and slotOverlay.CarryAnimationSlot ~= nil then return effective("CarryAnimationSlot") or 0 end
			return serverValue
		end

		local function isEmptyish(v)
			return v == nil or (type(v) == "table" and next(v) == nil)
		end

		local function sameValue(a, b)
			if isEmptyish(a) and isEmptyish(b) then return true end
			if type(a) == "table" and type(b) == "table" then
				if #a ~= #b then return false end
				for i = 1, #a do
					if not sameValue(a[i], b[i]) then return false end
				end
				return true
			end
			return a == b
		end

		origSetTerm = hookFn(CharRegistry, "SetTerm", function(self, term, value)
			if not running then
				return origSetTerm(self, term, value)
			end
			if term == "Emote" and fakeEmote then
				local p = rawget(self, "Parent")
				if type(p) == "table" and p.Local then
					if (value == nil or value == 0) and (os.clock() - lastEmoteSetClock < 0.25) then
						value = fakeEmote
					elseif value ~= fakeEmote then
						fakeEmote = nil
						stopCustomEmoteTrack()
					end
				end
			end
			if term == "Carried" then
				local p = rawget(self, "Parent")
				if type(p) == "table" and p.Local then
					lastRealCarried = value
				end
				if type(value) == "string" and isActive() and slotOverlay.CarryAnimationSlot ~= nil then
					local carrier = string.split(value, ":")[1]
					local lc = CharacterService:GetLocalCharacter()
					local my_tag = lc and lc.Tag
					if my_tag ~= nil and tonumber(carrier) == tonumber(my_tag) then
						value = carrier .. ":" .. tostring(effective("CarryAnimationSlot") or 0)
						carryTouched = true
					end
				end
			end
			if IS_OVERRIDDEN[term] then
				local p = rawget(self, "Parent")
				if type(p) == "table" and p.Local then
					local sv = getSV(self)
					sv[term] = deepCopy(value)
					local want = desired(term, value)
					if isActive() and hasOverlayFor(term) then
						markTouched(self, term)
					end
					value = want
				end
			end
			return origSetTerm(self, term, value)
		end)
		if not origSetTerm then
			warn("[NV-VIP] UnlockAll gagal hook CharRegistry.SetTerm")
			for _, fn in ipairs(restorers) do fn() end
			return nil
		end

		local function restoreTerm(reg, term, force)
			local sv = serverVal[reg]
			if not sv or not origSetTerm then return end
			local real = sv[term]
			if real == nil then real = emptyFor(term) end
			local okD, cur = pcall(function() return reg.Data[term] end)
			if not okD then return end
			if force then
				local empty = emptyFor(term)
				if not sameValue(cur, empty) then
					pcall(origSetTerm, reg, term, empty)
				end
				pcall(origSetTerm, reg, term, deepCopy(real))
			elseif not sameValue(real, cur) then
				pcall(origSetTerm, reg, term, deepCopy(real))
			end
		end

		refreshLocal = function()
			if not running or state.cleaning or not isActive() then return end
			for _, c in CharacterService:GetCharacters() do
				local reg = c.Local and c.DataRegistry
				if reg then
					local sv = getSV(reg)
					for _, term in ipairs(OVERRIDE_TERMS) do
						if hasOverlayFor(term) then
							local want = desired(term, sv[term])
							local okD, cur = pcall(function() return reg.Data[term] end)
							if okD and not sameValue(want, cur) then
								markTouched(reg, term)
								pcall(origSetTerm, reg, term, deepCopy(want))
							end
						elseif isTouched(reg, term) then
							restoreTerm(reg, term, true)
							clearTouched(reg, term)
						end
					end
				end
			end
		end

		local function restoreLocal(withDelayed)
			local list = {}
			for reg, terms in pairs(touchedTerms) do
				for term in pairs(terms) do
					list[#list + 1] = { reg, term }
				end
				touchedTerms[reg] = nil
			end
			local hadCarry = carryTouched
			carryTouched = false

			local function pass(force)
				for _, it in ipairs(list) do
					pcall(restoreTerm, it[1], it[2], force)
				end
				if hadCarry then
					pcall(function()
						for _, c in CharacterService:GetCharacters() do
							local reg = c.Local and c.DataRegistry
							if reg and origSetTerm then
								pcall(origSetTerm, reg, "Carried", lastRealCarried)
							end
						end
					end)
				end
			end

			pass(true)
			if withDelayed then
				task.delay(0.3, function() if not enabled then pass(true) end end)
				task.delay(1.0, function() if not enabled then pass(false) end end)
			end
		end

		task.spawn(function()
			while running and state.alive and not state.cleaning do
				if isActive() then
					pcall(refreshLocal)
				end
				task.wait(0.5)
			end
		end)

		local api = {}
		api.interceptRemoteFire = interceptRemoteFire

		function api.set(v)
			v = v and true or false
			if v == enabled then return end
			enabled = v
			if not v then
				if fakeEmote then
					fakeEmote = nil
					pcall(setLocalEmote, 0)
					stopCustomEmoteTrack(true)
				else
					stopCustomEmoteTrack()
				end
				pcall(pushObservers)
				restoreLocal(true)
			else
				pcall(fireAll)
			end
		end

		function api.stop()
			enabled = false
			state.unlockAll = false
			running = false
			pcall(function()
				if fakeEmote then
					fakeEmote = nil
					setLocalEmote(0)
					stopCustomEmoteTrack(true)
				end
			end)
			stopCustomEmoteTrack()
			table.clear(slotOverlay)
			table.clear(skinOverlay)
			pcall(pushObservers)
			restoreLocal(true)
			for _, fn in ipairs(restorers) do fn() end
			table.clear(restorers)
		end

		return api
	end

	local function applyUnlockWant()
		if unlockWorking then return end
		unlockWorking = true
		pcall(function()
			while state.alive and not state.cleaning do
				local want = unlockWant

				if want and not unlockAllApi then
					local failed = false
					if unlockFailCount >= 2 then
						failed = true
					else
						unlockFailCount += 1
						local ok, api = pcall(buildUnlockAll)
						if ok and api then
							unlockAllApi = api
							unlockFailCount = 0
							if state.cleaning then
								pcall(api.stop)
								unlockAllApi = nil
								return
							end
						else
							if not ok then
								warn("[NV-VIP] buildUnlockAll runtime error:", tostring(api))
							end
							if unlockFailCount >= 2 then
								failed = true
							end
						end
					end
					if failed then
						unlockWant = false
						state.unlockAll = false
						showFeatureNotif("unlock all gagal", false)
						pcall(syncAllSwitches)
					end
				end

				if unlockAllApi and not state.cleaning then
					pcall(unlockAllApi.set, unlockWant)
				end

				if unlockWant == want then break end
			end
		end)
		unlockWorking = false
	end

	local function setUnlockAll(on, silent)
		local want = on == true
		local changed = (state.unlockAll ~= want)
		state.unlockAll = want
		unlockWant = want
		if want then
			unlockFailCount = 0
		end
		if changed and not silent then
			showFeatureNotif("unlock all", want)
		end
		pcall(syncAllSwitches)
		task.spawn(applyUnlockWant)
	end

	local hookInstalled = false
	local oldNamecall = nil
	if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
		local okHook = pcall(function()
			oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
				if not state.alive or state.cleaning then return oldNamecall(self, ...) end
				local method = getnamecallmethod()
				if method == "FireServer" or method == "fireServer" then
					if self == charDataRemote and hasDownPayload(...) and state.safeDownTp then
						task.defer(triggerSafeDownTpNow)
					end
					if self == charDataRemote and hasRagdollOrDownPayload(...) then
						state.ragdollSignalFlag = true
						if state.streakGuard then task.defer(function() triggerStreakGuardNow("namecall") end) end
					end
					if unlockAllApi and unlockAllApi.interceptRemoteFire(self, ...) then
						return
					end
				end
				return oldNamecall(self, ...)
			end)
			hookInstalled = true
		end)
		if not okHook then hookInstalled = false end
	end

	local function syncStreakCycle()
		if getStateVal("MapLoading") == true then return end
		local roundStatus = getStateVal("RoundStatus")
		local mapObj = workspace:FindFirstChild("Map")
		local mapAttr = mapObj and tostring(mapObj:GetAttribute("MapName") or "") or ""
		local cycleKey = tostring(roundStatus) .. "|" .. mapAttr

		if cycleKey ~= state.lastCycleKey then
			state.lastCycleKey = cycleKey
			if roundStatus == 1 or roundStatus == 0 or mapAttr == "" then
				state.streakLockedThisCycle = false
				state.ragdollSignalFlag = false
			end
		end

		local ragdollNow = checkCharacterRagdollOrDown()
		if ragdollNow and not state.wasRagdollState then
			state.ragdollSignalFlag = true
		end
		state.wasRagdollState = ragdollNow

		if state.alive and state.streakGuard and (state.ragdollSignalFlag or ragdollNow) and not state.streakLockedThisCycle then
			triggerStreakGuardNow("cycle")
		end
	end

	local function getRoundPhase(roundStatus, timeVal, mapLoading, voting)
		if mapLoading then return nil end
		if voting then return "Map voting" end
		if roundStatus == 1 and type(timeVal) == "number" and timeVal <= 30 then return "Intermission" end
		return nil
	end

	local function stepRoundControl(dt)
		if not state.skipInter and not state.twoMinutesTime and not state.skipVote and not state.specialRound then return end
		state.roundClock += dt
		if state.roundClock < 0.25 then return end
		state.roundClock = 0

		local roundStatus = getStateVal("RoundStatus")
		local timeVal = getStateVal("Time")
		local mapLoading = getStateVal("MapLoading") == true
		local voting = getStateVal("Voting") == true
		if mapLoading then return end

		local phase = getRoundPhase(roundStatus, timeVal, mapLoading, voting)
		if phase ~= state.roundPhase then
			state.roundPhase = phase
			state.roundCmdSent = false
			state.specialSent = false
		end
		if roundStatus ~= state.lastRoundStatus then
			state.lastRoundStatus = roundStatus
			if roundStatus == 2 then
				state.twoMinCmdSent = false
				if state.skipInter then
					state.roundCmdSent = false
				end
			elseif roundStatus == 1 and state.skipInter then
				state.roundCmdSent = false
			end
		end
		if os.clock() - state.lastRoundAttempt < 2 then return end

		if phase == "Intermission" and state.specialRound and not state.specialSent then
			state.lastRoundAttempt = os.clock()
			if fireAdminCmd("!specialround " .. state.specialRound) then state.specialSent = true end
			return
		end

		local shouldSkipPhase = (phase == "Map voting" and state.skipVote) or (phase == "Intermission" and state.skipInter)
		if shouldSkipPhase and not state.roundCmdSent then
			state.lastRoundAttempt = os.clock()
			if fireAdminCmd("!time 1") then state.roundCmdSent = true end
			return
		end

		if state.twoMinutesTime and roundStatus == 2 and not voting and type(timeVal) == "number" and timeVal <= 180 and not state.twoMinCmdSent then
			state.lastRoundAttempt = os.clock()
			if fireAdminCmd("!time 120") then state.twoMinCmdSent = true end
		end
	end

	local function clearNoclipParts()
		for part, oldCollide in pairs(noclipParts) do
			if part and part.Parent then pcall(function() part.CanCollide = oldCollide end) end
			noclipParts[part] = nil
		end
	end

	local function setNoclip(on, silent)
		state.nc = (on == true)
		if not state.nc then
			clearNoclipParts()
		else
			local char = player.Character
			if char then
				for _, p in ipairs(char:GetDescendants()) do
					if p:IsA("BasePart") and noclipParts[p] == nil then
						noclipParts[p] = p.CanCollide
						pcall(function() p.CanCollide = false end)
					end
				end
			end
		end
		if not silent and type(notifyFeature) == "function" then
			notifyFeature("no clip", state.nc and "ON" or "OFF", state.nc)
		end
	end

	local flyObjs = {}
	local function cleanupFlyInstances()
		for _, obj in ipairs(flyObjs) do pcall(function() obj:Destroy() end) end
		table.clear(flyObjs)
		if not state.orbit then pcall(function() workspace.Gravity = state.baseGravity end) end
		local r, h = getRoot(), getHum()
		zeroVel(r)
		if h then pcall(function() h:ChangeState(Enum.HumanoidStateType.Freefall) end) end
	end

	local function attachFlyInstances()
		cleanupFlyInstances()
		local r, h = getRoot(), getHum()
		if not r or not h then return false end
		if type(workspace.Gravity) == "number" and workspace.Gravity > 10 then state.baseGravity = workspace.Gravity end
		pcall(function() workspace.Gravity = 0 end)

		local att = Instance.new("Attachment"); att.Parent = r
		local lv = Instance.new("LinearVelocity")
		lv.Attachment0 = att; lv.RelativeTo = Enum.ActuatorRelativeTo.World; lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
		lv.MaxForce = math.huge; lv.VectorVelocity = Vector3.zero; lv.Parent = r

		local ao = Instance.new("AlignOrientation")
		ao.Attachment0 = att; ao.Mode = Enum.OrientationAlignmentMode.OneAttachment; ao.MaxTorque = math.huge
		ao.Responsiveness = 25; ao.CFrame = r.CFrame; ao.Parent = r

		flyObjs = { att, lv, ao }
		pcall(function() h:ChangeState(Enum.HumanoidStateType.Physics) end)
		return true
	end

	local setOrbit = nil
	local function setFly(on, silent)
		state.fly = (on == true)
		if state.fly then
			if state.orbit and setOrbit then setOrbit(false, false, true) end
			attachFlyInstances()
		else
			cleanupFlyInstances()
		end
		if not silent and type(notifyFeature) == "function" then
			notifyFeature("fly", state.fly and "ON" or "OFF", state.fly)
		end
	end

	setOrbit = function(on, returnStart, silent)
		state.orbit = (on == true)
		local r = getRoot()
		if not state.orbit then
			if not state.fly then pcall(function() workspace.Gravity = state.baseGravity end) end
			if returnStart and r and state.savedCF then zeroVel(r, state.savedCF) else zeroVel(r) end
			state.savedCF = nil; state.orbitBasePos = nil; state.orbitCenter = nil
			if not silent and type(notifyFeature) == "function" then
				notifyFeature("sky orbit", "OFF", false)
			end
			return
		end
		if state.fly then setFly(false, true) end
		if type(workspace.Gravity) == "number" and workspace.Gravity > 10 then state.baseGravity = workspace.Gravity end
		if r then
			state.savedCF = r.CFrame
			state.orbitBasePos = r.Position
			state.orbitCenter = state.orbitBasePos + Vector3.new(0, cfg.orbitHeight, 0)
		end
		state.orbitAngle = 0
		pcall(function() workspace.Gravity = 0 end)
		if not silent and type(notifyFeature) == "function" then
			notifyFeature("sky orbit", "ON", true)
		end
	end

	local function applyTimeChanges()
		if not state.timeChanges then return end
		pcall(function() if Lighting.ClockTime ~= cfg.clockTime then Lighting.ClockTime = cfg.clockTime end end)
	end

	local function setTimeChanges(on)
		state.timeChanges = (on == true)
		if state.timeChanges then
			if state.savedClockTime == nil then
				local ok, v = pcall(function() return Lighting.ClockTime end)
				if ok then state.savedClockTime = v end
			end
			applyTimeChanges()
		elseif state.savedClockTime ~= nil then
			local v = state.savedClockTime; state.savedClockTime = nil
			pcall(function() Lighting.ClockTime = v end)
		end
	end

	local function applySkybox()
		if not state.skyboxOn then return end
		local preset = skyPresets[cfg.skyPreset]
		if not preset then return end
		if not state.skyInst or not state.skyInst.Parent then
			local existing = Lighting:FindFirstChildOfClass("Sky")
			state.skyCreated = false; state.skyOrig = {}
			if not existing then
				existing = Instance.new("Sky"); existing.Name = "NV_Sky"; existing.Parent = Lighting
				state.skyCreated = true
			end
			state.skyInst = existing
		end
		local sky = state.skyInst
		for k, v in pairs(preset) do
			pcall(function()
				if not state.skyCreated and state.skyOrig[k] == nil then state.skyOrig[k] = sky[k] end
				if sky[k] ~= v then sky[k] = v end
			end)
		end
	end

	local function setSkyboxEnabled(on)
		state.skyboxOn = (on == true)
		if state.skyboxOn then
			applySkybox()
		elseif state.skyInst then
			if state.skyCreated then pcall(function() state.skyInst:Destroy() end)
			elseif state.skyInst.Parent then
				for k, v in pairs(state.skyOrig) do pcall(function() state.skyInst[k] = v end) end
			end
			state.skyInst = nil; state.skyCreated = false; state.skyOrig = {}
		end
	end

	local lightProps = { "GlobalShadows", "Brightness", "Ambient", "OutdoorAmbient", "ClockTime", "ExposureCompensation", "FogEnd" }
	local brightVals = { GlobalShadows = false, Brightness = 3, Ambient = Color3.new(1, 1, 1), OutdoorAmbient = Color3.new(1, 1, 1), ClockTime = 12, ExposureCompensation = 0.5, FogEnd = 1e10 }

	local function setFullBright(on)
		state.fullBright = (on == true)
		if state.fullBright then
			if not state.savedLighting then
				state.savedLighting = {}
				for _, prop in ipairs(lightProps) do state.savedLighting[prop] = Lighting[prop] end
			end
			for prop, val in pairs(brightVals) do pcall(function() Lighting[prop] = val end) end
		elseif state.savedLighting then
			for prop, val in pairs(state.savedLighting) do pcall(function() Lighting[prop] = val end) end
			state.savedLighting = nil
		end
	end

	local function clearWallConns()
		for _, c in ipairs(wallConns) do pcall(function() c:Disconnect() end) end
		table.clear(wallConns)
	end

	local function restoreWalls()
		for part, info in pairs(wallOriginals) do
			if part and part.Parent then
				pcall(function()
					part.Color = info.Color
					part.Transparency = info.Transparency
					part.LocalTransparencyModifier = info.LocalTransparencyModifier
				end)
			end
			wallOriginals[part] = nil
		end
	end

	local function styleWall(part)
		if not state.invisWalls or not part:IsA("BasePart") then return end
		if not wallOriginals[part] then
			wallOriginals[part] = { Color = part.Color, Transparency = part.Transparency, LocalTransparencyModifier = part.LocalTransparencyModifier }
		end
		pcall(function()
			part.Color = Color3.fromRGB(64, 188, 240)
			part.Transparency = 0.5
			part.LocalTransparencyModifier = 0
		end)
	end

	local function setInvisWalls(on, silent)
		state.invisWalls = (on == true)
		clearWallConns()
		if not state.invisWalls then
			restoreWalls()
		else
			local function bindInvisFolder(folder)
				if not folder then return end
				for _, d in ipairs(folder:GetDescendants()) do styleWall(d) end
				table.insert(wallConns, folder.DescendantAdded:Connect(styleWall))
			end
			local function bindMap(mapObj)
				if not mapObj then return end
				bindInvisFolder(mapObj:FindFirstChild("InvisParts"))
				table.insert(wallConns, mapObj.ChildAdded:Connect(function(ch)
					if ch.Name == "InvisParts" then bindInvisFolder(ch) end
				end))
			end
			bindMap(workspace:FindFirstChild("Map"))
			table.insert(wallConns, workspace.ChildAdded:Connect(function(ch)
				if ch.Name == "Map" then bindMap(ch) end
			end))
		end
		if not silent and type(notifyFeature) == "function" then
			notifyFeature("show invis walls", state.invisWalls and "ON" or "OFF", state.invisWalls)
		end
	end

	local function setHideLogo(on, silent)
		if isComputer and on == true and keybinds["Info::hide logo"] == nil then
			state.hideLogo = false
			applyLogoVisibility()
			return
		end
		state.hideLogo = (on == true)
		applyLogoVisibility()
		if not silent and type(notifyFeature) == "function" then
			notifyFeature("hide logo", state.hideLogo and "ON" or "OFF", state.hideLogo)
		end
	end

	do
		local activeDragInput = nil
		local dragMoved = false
		local startInputPos = Vector2.zero
		local startBubbleOffset = Vector2.new(LOGO_MARGIN_X, 600)

		track(bubble.InputBegan, function(input)
			if not state.alive or state.cleaning or activeDragInput ~= nil then return end
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				activeDragInput = input
				dragMoved = false
				startInputPos = Vector2.new(input.Position.X, input.Position.Y)
				startBubbleOffset = savedLogoPos or Vector2.new(bubble.Position.X.Offset, bubble.Position.Y.Offset)
			end
		end)

		track(UserInputService.InputChanged, function(input)
			if activeDragInput == nil or input ~= activeDragInput or not state.alive or state.cleaning then return end
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
				local now = Vector2.new(input.Position.X, input.Position.Y)
				local delta = now - startInputPos
				if delta.Magnitude > 6 then dragMoved = true end
				if dragMoved then
					local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
					local w, h = LOGO_SIZE_X, LOGO_SIZE_Y
					local nx = math.clamp(startBubbleOffset.X + delta.X, 4, math.max(4, vp.X - w - 4))
					local ny = math.clamp(startBubbleOffset.Y + delta.Y, 4, math.max(4, vp.Y - h - 4))
					savedLogoPos = Vector2.new(nx, ny)
					bubble.AnchorPoint = Vector2.new(0, 0)
					bubble.Position = UDim2.fromOffset(nx, ny)
				end
			end
		end)

		track(UserInputService.InputEnded, function(input)
			if activeDragInput == nil or input ~= activeDragInput then return end
			if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
				local wasMoved = dragMoved
				activeDragInput = nil
				dragMoved = false
				if wasMoved then
					savedLogoPos = Vector2.new(bubble.Position.X.Offset, bubble.Position.Y.Offset)
				elseif state.alive and not state.cleaning then
					if state.hideLogo then
						state.hideLogo = false
					end
					bubble.Visible = false
					win.Visible = true
					local targetCat = "Info"
					if not firstOpenDone then
						firstOpenDone = true
						targetCat = "Info"
					else
						targetCat = activeCategory or "Info"
					end
					if type(selectCategory) == "function" then
						selectCategory(targetCat)
					else
						syncAllSwitches()
					end
				end
			end
		end)
	end

	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 44)
	header.BackgroundColor3 = COL_BG_ELEV
	header.BorderSizePixel = 0
	header.Parent = win
	addDivider(header)

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(0, 126, 1, 0)
	titleLbl.Position = UDim2.fromOffset(14, 0)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = "NV-VIP"
	titleLbl.TextColor3 = COL_RED_SOFT
	titleLbl.TextStrokeTransparency = 1
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.TextYAlignment = Enum.TextYAlignment.Center
	titleLbl.Font = Enum.Font.GothamBlack
	titleLbl.TextSize = 24
	titleLbl.Parent = header

	local welcomeLbl = Instance.new("TextLabel")
	welcomeLbl.AnchorPoint = Vector2.new(0.5, 0.5)
	welcomeLbl.Size = UDim2.new(0, 150, 1, 0)
	welcomeLbl.Position = UDim2.new(0.5, 16, 0.5, 0)
	welcomeLbl.BackgroundTransparency = 1
	welcomeLbl.Text = "Welcome"
	welcomeLbl.TextColor3 = COL_WHITE_SOFT
	welcomeLbl.TextStrokeTransparency = 1
	welcomeLbl.TextXAlignment = Enum.TextXAlignment.Center
	welcomeLbl.TextYAlignment = Enum.TextYAlignment.Center
	welcomeLbl.Font = Enum.Font.GothamBold
	welcomeLbl.TextSize = 13
	welcomeLbl.Parent = header

	local minBtn = Instance.new("TextButton")
	minBtn.Size = UDim2.fromOffset(34, 26)
	minBtn.Position = UDim2.new(1, -42, 0.5, -13)
	minBtn.BackgroundColor3 = COL_RED_ACTIVE
	minBtn.TextColor3 = COL_WHITE_SOFT
	minBtn.TextStrokeTransparency = 1
	minBtn.Font = Enum.Font.GothamBlack
	minBtn.TextSize = 16
	minBtn.Text = "-"
	minBtn.Parent = header
	Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

	local gotoPicker = Instance.new("Frame")
	gotoPicker.Name = "GotoPlayerPicker"
	gotoPicker.Size = UDim2.fromOffset(200, 178)
	gotoPicker.Position = UDim2.new(0.5, -100, 0.54, -89)
	gotoPicker.BackgroundColor3 = COL_BG_DARK
	gotoPicker.BackgroundTransparency = 0.03
	gotoPicker.BorderSizePixel = 0
	gotoPicker.Visible = false
	gotoPicker.ZIndex = 30
	gotoPicker.Parent = gui
	Instance.new("UICorner", gotoPicker).CornerRadius = UDim.new(0, 7)

	local searchBox = Instance.new("TextBox")
	searchBox.Size = UDim2.new(1, -40, 0, 22)
	searchBox.Position = UDim2.fromOffset(8, 8)
	searchBox.BackgroundColor3 = COL_BG_ELEV
	searchBox.BackgroundTransparency = 0.04
	searchBox.BorderSizePixel = 0
	searchBox.PlaceholderText = "Cari player..."
	searchBox.Text = ""
	searchBox.TextColor3 = COL_WHITE_SOFT
	searchBox.PlaceholderColor3 = COL_PLACEHOLDER
	searchBox.TextStrokeTransparency = 1
	searchBox.Font = Enum.Font.GothamBold
	searchBox.TextSize = 10
	searchBox.ClearTextOnFocus = false
	searchBox.ZIndex = 31
	searchBox.Parent = gotoPicker
	Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 5)

	local closeGoto = Instance.new("TextButton")
	closeGoto.Size = UDim2.fromOffset(24, 22)
	closeGoto.Position = UDim2.new(1, -32, 0, 8)
	closeGoto.BackgroundColor3 = COL_RED_ACTIVE
	closeGoto.BorderSizePixel = 0
	closeGoto.Text = "X"
	closeGoto.TextColor3 = COL_WHITE_SOFT
	closeGoto.TextStrokeTransparency = 1
	closeGoto.Font = Enum.Font.GothamBlack
	closeGoto.TextSize = 10
	closeGoto.ZIndex = 31
	closeGoto.Parent = gotoPicker
	Instance.new("UICorner", closeGoto).CornerRadius = UDim.new(0, 5)

	local gotoScroll = Instance.new("ScrollingFrame")
	gotoScroll.Size = UDim2.new(1, -16, 1, -38)
	gotoScroll.Position = UDim2.fromOffset(8, 34)
	gotoScroll.BackgroundTransparency = 1
	gotoScroll.BorderSizePixel = 0
	gotoScroll.ScrollBarThickness = 3
	gotoScroll.ZIndex = 31
	gotoScroll.Parent = gotoPicker

	local gotoLayout = Instance.new("UIListLayout")
	gotoLayout.Padding = UDim.new(0, 4)
	gotoLayout.Parent = gotoScroll
	track(gotoLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		gotoScroll.CanvasSize = UDim2.fromOffset(0, gotoLayout.AbsoluteContentSize.Y + 6)
	end)

	local function rebuildPlayerList()
		for _, ch in ipairs(gotoScroll:GetChildren()) do
			if ch:IsA("TextButton") then ch:Destroy() end
		end
		local q = string.lower(searchBox.Text or "")
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local dn, un = p.DisplayName or p.Name, p.Name
				if q == "" or string.find(string.lower(dn), q, 1, true) or string.find(string.lower(un), q, 1, true) then
					local item = Instance.new("TextButton")
					item.Size = UDim2.new(1, -4, 0, 23)
					item.BackgroundColor3 = COL_BG_ELEV
					item.BackgroundTransparency = 0.04
					item.BorderSizePixel = 0
					item.TextColor3 = COL_WHITE_SOFT
					item.TextStrokeTransparency = 1
					item.Font = Enum.Font.GothamBold
					item.TextSize = 9.5
					item.Text = dn .. " (@" .. un .. ")"
					item.TextTruncate = Enum.TextTruncate.AtEnd
					item.ZIndex = 32
					item.Parent = gotoScroll
					Instance.new("UICorner", item).CornerRadius = UDim.new(0, 5)
					item.MouseButton1Click:Connect(function()
						local tr = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
						if tr then zeroVel(getRoot(), tr.CFrame * CFrame.new(0, 0, 3.5)) end
						gotoPicker.Visible = false
						searchBox.Text = ""
					end)
				end
			end
		end
	end

	track(searchBox:GetPropertyChangedSignal("Text"), rebuildPlayerList)
	closeGoto.MouseButton1Click:Connect(function()
		gotoPicker.Visible = false
		searchBox.Text = ""
	end)

	local DROPDOWN_WIDTH = 148
	local DROPDOWN_HEIGHT = 112

	local listDropdown = Instance.new("ScrollingFrame")
	listDropdown.Name = "ListDropdown"
	listDropdown.Size = UDim2.fromOffset(DROPDOWN_WIDTH, DROPDOWN_HEIGHT)
	listDropdown.BackgroundColor3 = COL_BG_DARK
	listDropdown.BackgroundTransparency = 0.04
	listDropdown.BorderSizePixel = 0
	listDropdown.ScrollBarThickness = 3
	listDropdown.CanvasSize = UDim2.fromOffset(0, 0)
	listDropdown.Visible = false
	listDropdown.ZIndex = 35
	listDropdown.Parent = gui
	Instance.new("UICorner", listDropdown).CornerRadius = UDim.new(0, 7)

	local ldLayout = Instance.new("UIListLayout")
	ldLayout.Padding = UDim.new(0, 4)
	ldLayout.Parent = listDropdown

	local ldPad = Instance.new("UIPadding")
	ldPad.PaddingTop = UDim.new(0, 5); ldPad.PaddingBottom = UDim.new(0, 5); ldPad.PaddingLeft = UDim.new(0, 5); ldPad.PaddingRight = UDim.new(0, 5)
	ldPad.Parent = listDropdown
	track(ldLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		listDropdown.CanvasSize = UDim2.fromOffset(0, ldLayout.AbsoluteContentSize.Y + 10)
	end)

	local function isFeatureLocked(feat)
		if feat.lockOutsideGame and not isInGame() then return true end
		if feat.requireShortcutOnPC and isComputer then
			local bindKey = (feat._bindKey or "")
			if bindKey ~= "" and keybinds[bindKey] == nil then
				return true
			end
		end
		return false
	end

	local switchUpdaters = {}
	local lastInGameState = nil

	syncAllSwitches = function()
		if not state.alive or state.cleaning then return end
		local inGame = isInGame()
		lastInGameState = inGame
		applyLogoVisibility()
		for _, fn in ipairs(switchUpdaters) do pcall(fn) end
	end

	minBtn.MouseButton1Click:Connect(function()
		gotoPicker.Visible = false
		listDropdown.Visible = false
		listeningBindKey = nil
		listeningBindCallback = nil
		win.Visible = false
		applyLogoPosition(false)
		applyLogoVisibility()
		syncAllSwitches()
	end)

	local activeDropdownAnchor = nil
	local function openDropdown(anchorBtn, items, getCurrent, onSelect, rowFrame)
		if listDropdown.Visible and activeDropdownAnchor == anchorBtn then
			listDropdown.Visible = false; activeDropdownAnchor = nil; return
		end
		activeDropdownAnchor = anchorBtn
		for _, ch in ipairs(listDropdown:GetChildren()) do
			if ch:IsA("TextButton") then ch:Destroy() end
		end
		local curVal = getCurrent()
		for _, itemName in ipairs(items) do
			local active = (string.lower(itemName) == string.lower(curVal or ""))
			local opt = Instance.new("TextButton")
			opt.Size = UDim2.new(1, -2, 0, 23)
			opt.BackgroundColor3 = active and COL_RED_ACTIVE or COL_BG_ELEV
			opt.BackgroundTransparency = active and 0.04 or 0.08
			opt.BorderSizePixel = 0
			opt.TextColor3 = COL_WHITE_SOFT
			opt.TextStrokeTransparency = 1
			opt.Font = Enum.Font.GothamBold
			opt.TextSize = 9.5
			opt.Text = itemName
			opt.TextTruncate = Enum.TextTruncate.AtEnd
			opt.ZIndex = 36
			opt.Parent = listDropdown
			Instance.new("UICorner", opt).CornerRadius = UDim.new(0, 5)
			opt.MouseButton1Click:Connect(function()
				onSelect(itemName)
				listDropdown.Visible = false; activeDropdownAnchor = nil
				syncAllSwitches()
			end)
		end
		local pos = anchorBtn.AbsolutePosition
		local sz = anchorBtn.AbsoluteSize
		local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local xPos = math.clamp(pos.X + sz.X - DROPDOWN_WIDTH, 8, math.max(8, vp.X - DROPDOWN_WIDTH - 8))
		local yPos = pos.Y + sz.Y + 26
		local availH = math.max(52, vp.Y - yPos - 8)
		local useH = math.min(DROPDOWN_HEIGHT, availH)
		listDropdown.Size = UDim2.fromOffset(DROPDOWN_WIDTH, useH)
		listDropdown.Position = UDim2.fromOffset(xPos, yPos)
		listDropdown.Visible = true
	end

	local body = Instance.new("Frame")
	body.Size = UDim2.new(1, 0, 1, -44)
	body.Position = UDim2.fromOffset(0, 44)
	body.BackgroundTransparency = 1
	body.Parent = win

	local sidebar = Instance.new("ScrollingFrame")
	sidebar.Size = UDim2.new(0, 122, 1, -10)
	sidebar.Position = UDim2.fromOffset(10, 6)
	sidebar.BackgroundColor3 = COL_BG_ELEV
	sidebar.BackgroundTransparency = 0.12
	sidebar.BorderSizePixel = 0
	sidebar.ScrollBarThickness = 2
	sidebar.CanvasSize = UDim2.fromOffset(0, 0)
	sidebar.Parent = body
	Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 6)

	local sbLayout = Instance.new("UIListLayout")
	sbLayout.Padding = UDim.new(0, 5)
	sbLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	sbLayout.SortOrder = Enum.SortOrder.LayoutOrder
	sbLayout.Parent = sidebar

	local sbPad = Instance.new("UIPadding")
	sbPad.PaddingTop = UDim.new(0, 6)
	sbPad.PaddingBottom = UDim.new(0, 6)
	sbPad.PaddingLeft = UDim.new(0, 6)
	sbPad.PaddingRight = UDim.new(0, 6)
	sbPad.Parent = sidebar

	sbLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sidebar.CanvasSize = UDim2.fromOffset(0, sbLayout.AbsoluteContentSize.Y + 14)
	end)

	local pageArea = Instance.new("Frame")
	pageArea.Size = UDim2.new(1, -142, 1, -10)
	pageArea.Position = UDim2.fromOffset(138, 6)
	pageArea.BackgroundTransparency = 1
	pageArea.Parent = body

	local categoriesData = {
		{
			name = "Info",
			features = {
				{
					label = "user",
					kind = "info",
					infoValue = (player.DisplayName or player.Name) .. " (@" .. player.Name .. ")",
					infoBlock = {
						device = deviceValueText,
						developer = "Noii @2ixty",
						versi = "v2.4",
						notes = {
							"Script ini masih dalam tahap pengembangan oleh developer.",
							"Dilarang keras memperjualbelikan script ini dalam bentuk apa pun.",
							"Pelanggar akan langsung di-blacklist oleh developer.",
						},
					},
				},
				{
					label = "hide logo",
					kind = "toggle",
					hasShortcut = true,
					requireShortcutOnPC = true,
					get = function() return state.hideLogo end,
					set = function(v) setHideLogo(v == true, false) end,
				},
				{
					label = "close script",
					kind = "tap_action",
					actionText = "X",
					run = function()
						if type(_G.NVCleanup) == "function" then pcall(_G.NVCleanup) end
					end,
				},
			},
		},
		{
			name = "Movement",
			features = {
				{
					label = "goto player",
					kind = "action",
					actionLabel = "PICK",
					actionBg = COL_RED_ACTIVE,
					actionTextColor = COL_WHITE_SOFT,
					run = function()
						listDropdown.Visible = false
						gotoPicker.Visible = not gotoPicker.Visible
						if gotoPicker.Visible then rebuildPlayerList() end
					end,
				},
				{
					label = "no clip",
					kind = "toggle",
					hasShortcut = true,
					get = function() return state.nc end,
					set = function(v) setNoclip(v == true, false) end,
				},
				{
					label = "set spawn",
					kind = "toggle",
					get = function() return state.spawn end,
					set = function(v)
						state.spawn = (v == true)
						local r = getRoot()
						if state.spawn and r then
							state.spawnCF = r.CFrame
						elseif not state.spawn then
							state.spawnCF = nil
						end
						if type(notifyFeature) == "function" then
							notifyFeature("set spawn", state.spawn and "ON" or "OFF", state.spawn)
						end
					end,
				},
				{
					label = "fly",
					kind = "toggle",
					hasShortcut = true,
					get = function() return state.fly end,
					set = function(v) setFly(v == true, false) end,
					subStepper = {
						label = "fly speed", step = 10, min = 10, max = 400,
						get = function() return cfg.flySpeed end,
						set = function(v) cfg.flySpeed = v end,
					},
				},
				{
					label = "sky orbit",
					kind = "toggle",
					hasShortcut = true,
					get = function() return state.orbit end,
					set = function(v) setOrbit(v == true, true, false) end,
					subStepper = {
						label = "orbit high", step = 10, min = 10, max = 5000,
						get = function() return cfg.orbitHeight end,
						set = function(v)
							cfg.orbitHeight = v
							if state.orbit and state.orbitBasePos then
								state.orbitCenter = state.orbitBasePos + Vector3.new(0, cfg.orbitHeight, 0)
							end
						end,
					},
				},
			},
		},
		{
			name = "Farming",
			features = {
				{
					label = "special round",
					kind = "action",
					actionLabel = function() return state.specialRound and string.upper(state.specialRound) or "NONE" end,
					actionBg = COL_RED_ACTIVE,
					actionTextColor = COL_WHITE_SOFT,
					run = function(btn, rowFrame)
						gotoPicker.Visible = false
						openDropdown(btn, specialRoundList, function() return state.specialRound or "None" end, function(chosen)
							state.specialRound = (chosen == "None") and nil or chosen
							state.specialSent = false
						end, rowFrame)
					end,
				},
				{
					label = "skip intermission",
					kind = "toggle",
					get = function() return state.skipInter end,
					set = function(v)
						state.skipInter = (v == true)
						if state.skipInter then
							state.roundCmdSent = false
						end
					end,
				},
				{
					label = "2minutes time",
					kind = "toggle",
					get = function() return state.twoMinutesTime end,
					set = function(v)
						state.twoMinutesTime = (v == true)
						if state.twoMinutesTime then state.twoMinCmdSent = false end
					end,
				},
				{
					label = "skip vote",
					kind = "toggle",
					get = function() return state.skipVote end,
					set = function(v) state.skipVote = (v == true) end,
				},
				{
					label = "anti afk",
					kind = "toggle",
					get = function() return state.antiAfk end,
					set = function(v) state.antiAfk = (v == true) end,
				},
				{
					label = "streak guard",
					kind = "toggle",
					get = function() return state.streakGuard end,
					set = function(v)
						state.streakGuard = (v == true)
						if type(notifyFeature) == "function" then
							notifyFeature("streak guard", state.streakGuard and "ON" or "OFF", state.streakGuard)
						end
						if state.streakGuard and (state.ragdollSignalFlag or checkCharacterRagdollOrDown()) and not state.streakLockedThisCycle then
							triggerStreakGuardNow("toggle")
						end
					end,
				},
			},
		},
		{
			name = "Survival",
			features = {
				{
					label = "farm token",
					kind = "toggle",
					get = function() return state.token end,
					set = function(v) state.token = (v == true) end,
				},
				{
					label = "anti nextbot",
					kind = "toggle",
					get = function() return state.antiBot end,
					set = function(v) state.antiBot = (v == true) end,
				},
				{
					label = "safe down tp",
					kind = "toggle",
					get = function() return state.safeDownTp end,
					set = function(v) state.safeDownTp = (v == true) end,
				},
			},
		},
		{
			name = "Visual",
			features = {
				{
					label = "unlock all",
					kind = "toggle",
					get = function() return state.unlockAll end,
					set = function(v) setUnlockAll(v == true, false) end,
				},
				{
					label = "headless",
					kind = "toggle",
					get = function() return state.headless end,
					set = function(v) setHeadless(v == true) end,
				},
				{
					label = "korblox",
					kind = "toggle",
					get = function() return state.korblox end,
					set = function(v) setKorblox(v == true) end,
				},
				{
					label = "time changes",
					kind = "toggle",
					get = function() return state.timeChanges end,
					set = function(v) setTimeChanges(v == true) end,
					subStepper = {
						label = "clock time", step = 0.5, min = 0, max = 24,
						get = function() return cfg.clockTime end,
						set = function(v) cfg.clockTime = math.floor(v * 100 + 0.5) / 100; applyTimeChanges() end,
					},
				},
				{
					label = "skybox",
					kind = "toggle",
					get = function() return state.skyboxOn end,
					set = function(v) setSkyboxEnabled(v == true) end,
					subAction = {
						label = "preset",
						actionLabel = function() return cfg.skyPreset and string.upper(cfg.skyPreset) or "PICK" end,
						actionBg = COL_RED_ACTIVE,
						actionTextColor = COL_WHITE_SOFT,
						run = function(btn, rowFrame)
							gotoPicker.Visible = false
							openDropdown(btn, skyPresetList, function() return cfg.skyPreset end, function(chosen)
								cfg.skyPreset = chosen
								if state.skyboxOn then applySkybox() end
							end, rowFrame)
						end,
					},
				},
				{
					label = "full bright",
					kind = "toggle",
					get = function() return state.fullBright end,
					set = function(v) setFullBright(v == true) end,
				},
				{
					label = "show invis walls",
					kind = "toggle",
					hasShortcut = true,
					get = function() return state.invisWalls end,
					set = function(v) setInvisWalls(v == true, false) end,
				},
			},
		},
	}

	for _, cat in ipairs(categoriesData) do
		for _, feat in ipairs(cat.features) do
			feat._bindKey = cat.name .. "::" .. feat.label
		end
	end

	track(UserInputService.InputBegan, function(inp, gameProcessed)
		if not state.alive or state.cleaning then return end
		if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end

		if listeningBindKey ~= nil then
			if inp.KeyCode == Enum.KeyCode.Backspace or inp.KeyCode == Enum.KeyCode.Delete or inp.KeyCode == Enum.KeyCode.Escape then
				keybinds[listeningBindKey] = nil
				if listeningBindKey == "Info::hide logo" and state.hideLogo then setHideLogo(false, true) end
			else
				for k, v in pairs(keybinds) do
					if v == inp.KeyCode and k ~= listeningBindKey then keybinds[k] = nil end
				end
				keybinds[listeningBindKey] = inp.KeyCode
			end
			listeningBindKey = nil
			local cb = listeningBindCallback
			listeningBindCallback = nil
			if type(cb) == "function" then pcall(cb) end
			syncAllSwitches()
			return
		end

		if gameProcessed then return end
		for _, cat in ipairs(categoriesData) do
			for _, feat in ipairs(cat.features) do
				if isComputer and feat.hasShortcut == true then
					local bindKey = feat._bindKey
					if keybinds[bindKey] == inp.KeyCode and not isFeatureLocked(feat) then
						if feat.kind == "toggle" then
							feat.set(not (feat.get() == true))
							syncAllSwitches()
						elseif feat.kind == "action" and type(feat.run) == "function" then
							feat.run()
							syncAllSwitches()
						end
					end
				end
			end
		end
	end)

	local catButtons, catPages = {}, {}

	selectCategory = function(name)
		if catPages[name] then
			activeCategory = name
		end
		listDropdown.Visible = false; activeDropdownAnchor = nil
		listeningBindKey = nil; listeningBindCallback = nil
		for k, b in pairs(catButtons) do
			local act = (k == activeCategory)
			b.BackgroundColor3 = act and COL_RED_ACTIVE or COL_BG_DARK
			b.TextColor3 = act and COL_WHITE_SOFT or COL_RED_SOFT
		end
		for k, p in pairs(catPages) do
			p.Visible = (k == activeCategory)
		end
		syncAllSwitches()
	end

	local function buildSubStepper(parentGroup, sub, yOffset)
		local subRow = Instance.new("Frame")
		subRow.Size = UDim2.new(1, 0, 0, 22)
		subRow.Position = UDim2.fromOffset(0, yOffset)
		subRow.BackgroundTransparency = 1
		subRow.Parent = parentGroup

		local subLbl = Instance.new("TextLabel")
		subLbl.Size = UDim2.new(1, -98, 1, 0)
		subLbl.Position = UDim2.fromOffset(10, 0)
		subLbl.BackgroundTransparency = 1
		subLbl.Text = sub.label
		subLbl.TextColor3 = COL_WHITE_SOFT
		subLbl.TextStrokeTransparency = 1
		subLbl.TextXAlignment = Enum.TextXAlignment.Left
		subLbl.TextYAlignment = Enum.TextYAlignment.Center
		subLbl.Font = Enum.Font.GothamBold
		subLbl.TextSize = 10.5
		subLbl.Parent = subRow

		local stepWrap = Instance.new("Frame")
		stepWrap.Size = UDim2.fromOffset(90, 18)
		stepWrap.AnchorPoint = Vector2.new(1, 0.5)
		stepWrap.Position = UDim2.new(1, 0, 0.5, 0)
		stepWrap.BackgroundTransparency = 1
		stepWrap.Parent = subRow

		local minusB = Instance.new("TextButton")
		minusB.Size = UDim2.fromOffset(20, 18)
		minusB.BackgroundColor3 = COL_RED_ACTIVE
		minusB.BorderSizePixel = 0
		minusB.Text = "-"
		minusB.TextColor3 = COL_WHITE_SOFT
		minusB.TextStrokeTransparency = 1
		minusB.Font = Enum.Font.GothamBold
		minusB.TextSize = 11
		minusB.Parent = stepWrap
		Instance.new("UICorner", minusB).CornerRadius = UDim.new(0, 5)

		local valLbl = Instance.new("TextLabel")
		valLbl.Size = UDim2.fromOffset(48, 18)
		valLbl.Position = UDim2.fromOffset(21, 0)
		valLbl.BackgroundTransparency = 1
		valLbl.TextColor3 = COL_WHITE_SOFT
		valLbl.TextStrokeTransparency = 1
		valLbl.TextYAlignment = Enum.TextYAlignment.Center
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextSize = 10.5
		valLbl.Parent = stepWrap

		local plusB = Instance.new("TextButton")
		plusB.Size = UDim2.fromOffset(20, 18)
		plusB.Position = UDim2.fromOffset(70, 0)
		plusB.BackgroundColor3 = COL_RED_ACTIVE
		plusB.BorderSizePixel = 0
		plusB.Text = "+"
		plusB.TextColor3 = COL_WHITE_SOFT
		plusB.TextStrokeTransparency = 1
		plusB.Font = Enum.Font.GothamBold
		plusB.TextSize = 11
		plusB.Parent = stepWrap
		Instance.new("UICorner", plusB).CornerRadius = UDim.new(0, 5)

		local function refreshVal() valLbl.Text = tostring(sub.get()) end
		table.insert(switchUpdaters, refreshVal)
		refreshVal()

		minusB.MouseButton1Click:Connect(function()
			sub.set(math.clamp(sub.get() - sub.step, sub.min, sub.max))
			syncAllSwitches()
		end)
		plusB.MouseButton1Click:Connect(function()
			sub.set(math.clamp(sub.get() + sub.step, sub.min, sub.max))
			syncAllSwitches()
		end)
	end

	local function buildSubAction(parentGroup, subAct, yOffset)
		local subRow = Instance.new("Frame")
		subRow.Size = UDim2.new(1, 0, 0, 22)
		subRow.Position = UDim2.fromOffset(0, yOffset)
		subRow.BackgroundTransparency = 1
		subRow.Parent = parentGroup

		local subLbl = Instance.new("TextLabel")
		subLbl.Size = UDim2.new(1, -104, 1, 0)
		subLbl.Position = UDim2.fromOffset(10, 0)
		subLbl.BackgroundTransparency = 1
		subLbl.Text = subAct.label
		subLbl.TextColor3 = COL_WHITE_SOFT
		subLbl.TextStrokeTransparency = 1
		subLbl.TextXAlignment = Enum.TextXAlignment.Left
		subLbl.TextYAlignment = Enum.TextYAlignment.Center
		subLbl.Font = Enum.Font.GothamBold
		subLbl.TextSize = 10.5
		subLbl.Parent = subRow

		local actBtn = Instance.new("TextButton")
		actBtn.Size = UDim2.fromOffset(90, 18)
		actBtn.AnchorPoint = Vector2.new(1, 0.5)
		actBtn.Position = UDim2.new(1, 0, 0.5, 0)
		actBtn.BackgroundColor3 = subAct.actionBg or COL_RED_ACTIVE
		actBtn.BorderSizePixel = 0
		actBtn.TextColor3 = subAct.actionTextColor or COL_WHITE_SOFT
		actBtn.TextStrokeTransparency = 1
		actBtn.TextTruncate = Enum.TextTruncate.AtEnd
		actBtn.Font = Enum.Font.GothamBold
		actBtn.TextSize = 9
		actBtn.Parent = subRow
		Instance.new("UICorner", actBtn).CornerRadius = UDim.new(0, 5)

		local function refreshSubAct()
			actBtn.Text = type(subAct.actionLabel) == "function" and subAct.actionLabel() or tostring(subAct.actionLabel)
		end
		table.insert(switchUpdaters, refreshSubAct)
		refreshSubAct()

		actBtn.MouseButton1Click:Connect(function()
			subAct.run(actBtn, subRow)
			syncAllSwitches()
		end)
	end

	local function buildBelowShortcutBox(parentGroup, feat, bindKey, yOffset)
		local subRow = Instance.new("Frame")
		subRow.Size = UDim2.new(1, 0, 0, 22)
		subRow.Position = UDim2.fromOffset(0, yOffset)
		subRow.BackgroundTransparency = 1
		subRow.Parent = parentGroup

		local subLbl = Instance.new("TextLabel")
		subLbl.Size = UDim2.new(1, -68, 1, 0)
		subLbl.Position = UDim2.fromOffset(10, 0)
		subLbl.BackgroundTransparency = 1
		subLbl.Text = "short cut"
		subLbl.TextColor3 = COL_PLACEHOLDER
		subLbl.TextStrokeTransparency = 1
		subLbl.TextXAlignment = Enum.TextXAlignment.Left
		subLbl.TextYAlignment = Enum.TextYAlignment.Center
		subLbl.Font = Enum.Font.GothamBold
		subLbl.TextSize = 10
		subLbl.Parent = subRow

		local boxBtn = Instance.new("TextButton")
		boxBtn.Size = UDim2.fromOffset(54, 18)
		boxBtn.AnchorPoint = Vector2.new(1, 0.5)
		boxBtn.Position = UDim2.new(1, 0, 0.5, 0)
		boxBtn.BackgroundColor3 = COL_KEY_BG
		boxBtn.BorderSizePixel = 0
		boxBtn.Text = "..."
		boxBtn.TextColor3 = COL_WHITE_SOFT
		boxBtn.TextStrokeTransparency = 1
		boxBtn.Font = Enum.Font.GothamBold
		boxBtn.TextSize = 9
		boxBtn.Parent = subRow
		Instance.new("UICorner", boxBtn).CornerRadius = UDim.new(0, 5)

		local function refreshBox()
			if listeningBindKey == bindKey then
				boxBtn.Text = "..."
				boxBtn.BackgroundColor3 = COL_KEY_ACTIVE
			elseif keybinds[bindKey] then
				boxBtn.Text = formatKeyCode(keybinds[bindKey])
				boxBtn.BackgroundColor3 = COL_KEY_BG
			else
				boxBtn.Text = "..."
				boxBtn.BackgroundColor3 = COL_KEY_BG
			end
		end
		table.insert(switchUpdaters, refreshBox)
		refreshBox()

		boxBtn.MouseButton1Click:Connect(function()
			if listeningBindKey == bindKey then
				listeningBindKey = nil
				listeningBindCallback = nil
			else
				listeningBindKey = bindKey
				listeningBindCallback = refreshBox
			end
			syncAllSwitches()
		end)
	end

	for idx, cat in ipairs(categoriesData) do
		local cBtn = Instance.new("TextButton")
		cBtn.LayoutOrder = idx
		cBtn.Size = UDim2.new(1, 0, 0, 26)
		cBtn.BorderSizePixel = 0
		cBtn.Text = cat.name
		cBtn.TextStrokeTransparency = 1
		cBtn.Font = Enum.Font.GothamBlack
		cBtn.TextSize = 11.5
		cBtn.Parent = sidebar
		Instance.new("UICorner", cBtn).CornerRadius = UDim.new(0, 5)
		catButtons[cat.name] = cBtn

		local page = Instance.new("ScrollingFrame")
		page.Size = UDim2.new(1, 0, 1, 0)
		page.BackgroundTransparency = 1
		page.BorderSizePixel = 0
		page.ScrollBarThickness = 3
		page.CanvasSize = UDim2.fromOffset(0, 0)
		page.Visible = false
		page.Parent = pageArea
		catPages[cat.name] = page

		local pLayout = Instance.new("UIListLayout")
		pLayout.Padding = UDim.new(0, 2)
		pLayout.SortOrder = Enum.SortOrder.LayoutOrder
		pLayout.Parent = page
		pLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			page.CanvasSize = UDim2.fromOffset(0, pLayout.AbsoluteContentSize.Y + 18)
		end)

		local pPad = Instance.new("UIPadding")
		pPad.PaddingTop = UDim.new(0, 4); pPad.PaddingLeft = UDim.new(0, 10); pPad.PaddingRight = UDim.new(0, 10)
		pPad.Parent = page

		cBtn.MouseButton1Click:Connect(function()
			selectCategory(cat.name)
		end)

		local orderCounter = 0
		for _, feat in ipairs(cat.features) do
			orderCounter += 1
			local showShortcut = isComputer and (feat.hasShortcut == true)
			local isInfoRow = (feat.kind == "info")
			local rowHeight = isInfoRow and 18 or 32

			local groupFrame = Instance.new("Frame")
			groupFrame.LayoutOrder = orderCounter
			groupFrame.BackgroundTransparency = 1
			groupFrame.Parent = page

			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, rowHeight)
			row.Position = UDim2.fromOffset(0, 0)
			row.BackgroundTransparency = 1
			row.Parent = groupFrame

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, isInfoRow and -182 or -118, 1, 0)
			lbl.Position = UDim2.fromOffset(0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = feat.label
			lbl.TextColor3 = COL_WHITE_SOFT
			lbl.TextStrokeTransparency = 1
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextYAlignment = Enum.TextYAlignment.Center
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = isInfoRow and 10.5 or 11.5
			lbl.Parent = row

			if isInfoRow then
				local vLbl = Instance.new("TextLabel")
				vLbl.Size = UDim2.new(0, 180, 1, 0)
				vLbl.Position = UDim2.new(1, -180, 0, 0)
				vLbl.BackgroundTransparency = 1
				vLbl.Text = tostring(feat.infoValue or "")
				vLbl.TextColor3 = COL_RED_SOFT
				vLbl.TextStrokeTransparency = 1
				vLbl.TextXAlignment = Enum.TextXAlignment.Right
				vLbl.TextYAlignment = Enum.TextYAlignment.Center
				vLbl.TextTruncate = Enum.TextTruncate.AtEnd
				vLbl.Font = Enum.Font.GothamBold
				vLbl.TextSize = 10
				vLbl.Parent = row

				if type(feat.infoBlock) == "table" then
					local blk = feat.infoBlock
					local metaRows = {
						{ k = "device", v = tostring(blk.device or "") },
						{ k = "developer", v = tostring(blk.developer or "") },
						{ k = "versi", v = tostring(blk.versi or "") },
					}
					local notesList = blk.notes or {}
					local notesHeight = (#notesList * 14) + 4
					local totalExtraHeight = (#metaRows * 18) + notesHeight + 4

					groupFrame.Size = UDim2.new(1, 0, 0, rowHeight + totalExtraHeight + 4)
					addDivider(groupFrame)

					local detailWrap = Instance.new("Frame")
					detailWrap.Size = UDim2.new(1, 0, 0, totalExtraHeight)
					detailWrap.Position = UDim2.fromOffset(0, rowHeight)
					detailWrap.BackgroundTransparency = 1
					detailWrap.Parent = groupFrame

					local yCursor = 0
					for _, m in ipairs(metaRows) do
						local mRow = Instance.new("Frame")
						mRow.Size = UDim2.new(1, 0, 0, 18)
						mRow.Position = UDim2.fromOffset(0, yCursor)
						mRow.BackgroundTransparency = 1
						mRow.Parent = detailWrap

						local mKey = Instance.new("TextLabel")
						mKey.Size = UDim2.new(0, 76, 1, 0)
						mKey.BackgroundTransparency = 1
						mKey.Text = m.k
						mKey.TextColor3 = COL_WHITE_SOFT
						mKey.TextStrokeTransparency = 1
						mKey.TextXAlignment = Enum.TextXAlignment.Left
						mKey.TextYAlignment = Enum.TextYAlignment.Center
						mKey.Font = Enum.Font.GothamBold
						mKey.TextSize = 10.5
						mKey.Parent = mRow

						local mVal = Instance.new("TextLabel")
						mVal.Size = UDim2.new(1, -80, 1, 0)
						mVal.Position = UDim2.fromOffset(80, 0)
						mVal.BackgroundTransparency = 1
						mVal.Text = m.v
						mVal.TextColor3 = COL_RED_SOFT
						mVal.TextStrokeTransparency = 1
						mVal.TextXAlignment = Enum.TextXAlignment.Right
						mVal.TextYAlignment = Enum.TextYAlignment.Center
						mVal.TextTruncate = Enum.TextTruncate.AtEnd
						mVal.Font = Enum.Font.GothamBold
						mVal.TextSize = 10
						mVal.Parent = mRow

						yCursor += 18
					end

					local nLbl = Instance.new("TextLabel")
					nLbl.Size = UDim2.new(1, 0, 0, notesHeight)
					nLbl.Position = UDim2.fromOffset(0, yCursor)
					nLbl.BackgroundTransparency = 1
					nLbl.Text = table.concat(notesList, "\n")
					nLbl.TextColor3 = COL_PLACEHOLDER
					nLbl.TextStrokeTransparency = 1
					nLbl.TextXAlignment = Enum.TextXAlignment.Left
					nLbl.TextYAlignment = Enum.TextYAlignment.Top
					nLbl.TextWrapped = true
					nLbl.Font = Enum.Font.GothamMedium
					nLbl.TextSize = 9.5
					nLbl.Parent = detailWrap
				else
					groupFrame.Size = UDim2.new(1, 0, 0, rowHeight + 2)
					addDivider(groupFrame)
				end
			elseif feat.kind == "tap_action" then
				local tapBtn = Instance.new("TextButton")
				tapBtn.Size = UDim2.fromOffset(36, 18)
				tapBtn.AnchorPoint = Vector2.new(1, 0.5)
				tapBtn.Position = UDim2.new(1, 0, 0.5, 0)
				tapBtn.BackgroundColor3 = COL_RED_ACTIVE
				tapBtn.BorderSizePixel = 0
				tapBtn.Text = tostring(feat.actionText or "X")
				tapBtn.TextColor3 = COL_WHITE_SOFT
				tapBtn.TextStrokeTransparency = 1
				tapBtn.Font = Enum.Font.GothamBold
				tapBtn.TextSize = 10
				tapBtn.AutoButtonColor = true
				tapBtn.Parent = row
				Instance.new("UICorner", tapBtn).CornerRadius = UDim.new(0, 5)

				tapBtn.MouseButton1Click:Connect(function()
					if type(feat.run) == "function" then feat.run() end
				end)
			elseif feat.kind == "toggle" then
				local pill = Instance.new("TextButton")
				pill.Size = UDim2.fromOffset(36, 18)
				pill.AnchorPoint = Vector2.new(1, 0.5)
				pill.Position = UDim2.new(1, 0, 0.5, 0)
				pill.BorderSizePixel = 0
				pill.Text = ""
				pill.AutoButtonColor = false
				pill.Active = true
				pill.ZIndex = 14
				pill.Parent = row
				Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

				local knob = Instance.new("Frame")
				knob.Size = UDim2.fromOffset(12, 12)
				knob.Position = UDim2.fromOffset(3, 3)
				knob.BackgroundColor3 = COL_WHITE_SOFT
				knob.BorderSizePixel = 0
				knob.ZIndex = 15
				knob.Parent = pill
				Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

				local function applyPillVisual(isOn, locked)
					local activeBool = (isOn == true)
					if locked then
						pill.BackgroundColor3 = COL_LOCKED_BG
						pill.Text = "LOCK"
						pill.TextColor3 = COL_LOCKED_TXT
						pill.TextStrokeTransparency = 1
						pill.Font = Enum.Font.GothamBold
						pill.TextSize = 7
						knob.BackgroundColor3 = COL_LOCKED_TXT
						knob.Position = activeBool and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
						lbl.TextColor3 = COL_LOCKED_TXT
					else
						pill.Text = ""
						pill.BackgroundColor3 = activeBool and COL_RED_ACTIVE or COL_TOGGLE_OFF
						knob.BackgroundColor3 = COL_WHITE_SOFT
						knob.Position = activeBool and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)
						lbl.TextColor3 = COL_WHITE_SOFT
					end
				end

				local function refresh()
					local locked = isFeatureLocked(feat)
					local okVal, rawVal = pcall(feat.get)
					local on = okVal and (rawVal == true) or false
					applyPillVisual(on, locked)
				end
				table.insert(switchUpdaters, refresh)
				refresh()

				pill.MouseButton1Click:Connect(function()
					if isFeatureLocked(feat) then
						refresh()
						return
					end
					listDropdown.Visible = false; activeDropdownAnchor = nil
					local okCur, curOn = pcall(feat.get)
					local nextState = not (okCur and curOn == true)
					pcall(feat.set, nextState)
					local okAfter, afterVal = pcall(feat.get)
					applyPillVisual(okAfter and (afterVal == true) or false, isFeatureLocked(feat))
				end)
			else
				local actBtn = Instance.new("TextButton")
				actBtn.Size = UDim2.fromOffset(108, 20)
				actBtn.AnchorPoint = Vector2.new(1, 0.5)
				actBtn.Position = UDim2.new(1, 0, 0.5, 0)
				actBtn.BackgroundColor3 = feat.actionBg or COL_RED_ACTIVE
				actBtn.BorderSizePixel = 0
				actBtn.TextColor3 = feat.actionTextColor or COL_WHITE_SOFT
				actBtn.TextStrokeTransparency = 1
				actBtn.TextTruncate = Enum.TextTruncate.AtEnd
				actBtn.Font = Enum.Font.GothamBold
				actBtn.TextSize = 9.5
				actBtn.Parent = row
				Instance.new("UICorner", actBtn).CornerRadius = UDim.new(0, 5)

				local function refreshAction()
					if isFeatureLocked(feat) then
						actBtn.Text = "LOCKED"
						actBtn.BackgroundColor3 = COL_LOCKED_BG
						actBtn.TextColor3 = COL_LOCKED_TXT
						lbl.TextColor3 = COL_LOCKED_TXT
					else
						actBtn.Text = type(feat.actionLabel) == "function" and feat.actionLabel() or tostring(feat.actionLabel)
						actBtn.BackgroundColor3 = feat.actionBg or COL_RED_ACTIVE
						actBtn.TextColor3 = feat.actionTextColor or COL_WHITE_SOFT
						lbl.TextColor3 = COL_WHITE_SOFT
					end
				end
				table.insert(switchUpdaters, refreshAction)
				refreshAction()

				actBtn.MouseButton1Click:Connect(function()
					if isFeatureLocked(feat) then syncAllSwitches(); return end
					feat.run(actBtn, row)
					syncAllSwitches()
				end)
			end

			if not isInfoRow then
				local nextY = 30
				if feat.subStepper then
					buildSubStepper(groupFrame, feat.subStepper, nextY)
					nextY += 23
				elseif feat.subAction then
					buildSubAction(groupFrame, feat.subAction, nextY)
					nextY += 23
				end

				if showShortcut then
					buildBelowShortcutBox(groupFrame, feat, feat._bindKey, nextY)
					nextY += 23
				end

				groupFrame.Size = UDim2.new(1, 0, 0, nextY + 3)
				if orderCounter < #cat.features then
					addDivider(groupFrame)
				end
			end
		end
	end

	selectCategory("Info")

	local function reapplyMovementOnSpawn()
		if state.nc then setNoclip(true, true) end
		if state.spawn and state.spawnCF and isInGame() then
			task.delay(0.15, function()
				if state.alive and not state.cleaning and state.spawn and state.spawnCF and isInGame() then
					zeroVel(getRoot(), state.spawnCF)
				end
			end)
		end
		if state.orbit then
			local r = getRoot()
			if r then
				state.orbitBasePos = r.Position
				state.orbitCenter = state.orbitBasePos + Vector3.new(0, cfg.orbitHeight, 0)
			end
			pcall(function() workspace.Gravity = 0 end)
		elseif state.fly then
			attachFlyInstances()
		end
	end

	track(player.Idled, function()
		if not state.alive or state.cleaning or not state.antiAfk then return end
		pcall(function()
			VirtualUser:CaptureController()
			VirtualUser:ClickButton2(Vector2.new(0, 0))
		end)
	end)

	track(player.CharacterAdded, function()
		if not state.alive or state.cleaning then return end
		clearNoclipParts()
		state.ragdollSignalFlag = false
		state.wasDownedAttr = false
		state.wasRagdollState = false
		reapplyMovementOnSpawn()
		if state.headless or state.korblox then
			pcall(scanVisualRigs)
			syncVisualRenderStep()
		end
		task.defer(syncAllSwitches)
	end)

	track(player.CharacterRemoving, function()
		if not state.alive or state.cleaning then return end
		cleanupFlyInstances()
		task.defer(syncAllSwitches)
	end)

	track(RunService.Stepped, function()
		if not state.alive or state.cleaning or not state.nc then return end
		local char = player.Character
		if char then
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") and p.CanCollide then
					if noclipParts[p] == nil then noclipParts[p] = p.CanCollide end
					p.CanCollide = false
				end
			end
		end
	end)

	local gameStateCheckClock = 0
	track(RunService.Heartbeat, function(dt)
		if not state.alive or state.cleaning then return end

		gameStateCheckClock += dt
		if gameStateCheckClock >= 0.35 then
			gameStateCheckClock = 0
			local curInGame = isInGame()
			if curInGame ~= lastInGameState then
				lastInGameState = curInGame
				if curInGame then reapplyMovementOnSpawn() end
			end
		end

		if state.safeDownTp then
			local char = player.Character
			local isDownAttr = (char and char:GetAttribute("Downed") == true) or (player:GetAttribute("Downed") == true)
			if isDownAttr and not state.wasDownedAttr then triggerSafeDownTpNow() end
			state.wasDownedAttr = isDownAttr
		else
			state.wasDownedAttr = false
		end

		syncStreakCycle()
		stepRoundControl(dt)
		applyTimeChanges()
		if state.skyboxOn and (not state.skyInst or not state.skyInst.Parent) then applySkybox() end

		local r = getRoot()
		if not r then return end

		if state.orbit and isInGame() then
			if not state.orbitCenter then
				state.orbitBasePos = r.Position
				state.orbitCenter = state.orbitBasePos + Vector3.new(0, cfg.orbitHeight, 0)
			end
			pcall(function() workspace.Gravity = 0 end)
			state.orbitAngle += dt * 4.5
			local pos = state.orbitCenter + Vector3.new(math.cos(state.orbitAngle) * 16, 0, math.sin(state.orbitAngle) * 16)
			zeroVel(r, CFrame.lookAt(pos, state.orbitCenter))
			return
		end

		if state.fly and isInGame() then
			if #flyObjs == 0 then attachFlyInstances() end
			local h = getHum()
			local cam = workspace.CurrentCamera or camera
			local vel = Vector3.zero
			if h and h.MoveDirection.Magnitude > 0.01 and cam then
				local look = cam.CFrame.LookVector
				local right = cam.CFrame.RightVector
				local flatLook = Vector3.new(look.X, 0, look.Z)
				local flatRight = Vector3.new(right.X, 0, right.Z)
				if flatLook.Magnitude > 0.001 then flatLook = flatLook.Unit else flatLook = Vector3.new(0, 0, -1) end
				if flatRight.Magnitude > 0.001 then flatRight = flatRight.Unit else flatRight = Vector3.new(1, 0, 0) end
				local dir = (look.Unit * h.MoveDirection:Dot(flatLook)) + (flatRight * h.MoveDirection:Dot(flatRight))
				if dir.Magnitude > 0.001 then vel = dir.Unit * cfg.flySpeed end
			end
			for _, obj in ipairs(flyObjs) do
				if obj:IsA("LinearVelocity") then obj.VectorVelocity = vel end
				if obj:IsA("AlignOrientation") and cam then obj.CFrame = CFrame.lookAt(r.Position, r.Position + cam.CFrame.LookVector) end
			end
			return
		end

		state.eventClock += dt
		if state.token and state.eventClock >= cfg.eventInterval then
			state.eventClock = 0
			local fx = workspace:FindFirstChild("Effects")
			local tickets = fx and fx:FindFirstChild("Tickets")
			local nearest, bestDist = nil, math.huge
			if tickets then
				for _, t in ipairs(tickets:GetChildren()) do
					if t:IsA("BasePart") then
						local d = (r.Position - t.Position).Magnitude
						if d < bestDist then bestDist, nearest = d, t end
					end
				end
			end
			if nearest then
				zeroVel(r, CFrame.new(nearest.Position))
				pcall(function()
					local prompt = nearest:FindFirstChildWhichIsA("ProximityPrompt", true)
					if prompt then fireproximityprompt(prompt) end
				end)
			end
		end

		state.botClock += dt
		if state.antiBot and state.botClock >= 0.2 then
			state.botClock = 0
			local playersFolder = workspace:FindFirstChild("Players")
			local nearBot = false
			if playersFolder then
				for _, bot in ipairs(playersFolder:GetChildren()) do
					if bot:GetAttribute("AI") == true then
						local br = bot:FindFirstChild("HumanoidRootPart")
						if br and (r.Position - br.Position).Magnitude < cfg.nextbotRange then
							nearBot = true; break
						end
					end
				end
			end
			if nearBot then
				local mapObj = workspace:FindFirstChild("Map")
				local spawns = mapObj and mapObj:FindFirstChild("ItemSpawns")
				local bestSpawn, farDist = nil, -math.huge
				if spawns then
					for _, sp in ipairs(spawns:GetChildren()) do
						if sp.Name == "ItemSpawn" and sp:IsA("BasePart") then
							local dist = (sp.Position - r.Position).Magnitude
							if dist > farDist then farDist, bestSpawn = dist, sp end
						end
					end
				end
				if bestSpawn then zeroVel(r, bestSpawn.CFrame + Vector3.new(0, 3, 0)) end
			end
		end
	end)

	_G.NVCleanup = function()
		if state.cleaning then return end
		state.cleaning = true
		state.alive = false
		unlockWant = false
		listeningBindKey = nil
		listeningBindCallback = nil
		_G.NVCleanup = nil

		pcall(function()
			if gui then gui.Enabled = false end
			if win then win.Visible = false end
			if notifContainer then notifContainer.Visible = false end
			if bubble then
				bubble.Visible = false
				bubble.Active = false
			end
			if bubbleText then bubbleText.Visible = false end
			if bubbleDot then bubbleDot.Visible = false end
		end)

		pcall(function()
			if unlockAllApi and type(unlockAllApi.stop) == "function" then unlockAllApi.stop() end
			unlockAllApi = nil
		end)

		pcall(function()
			if renderStepBound then
				RunService:UnbindFromRenderStep("NV_HeadlessKorblox")
				renderStepBound = false
			end
			restoreHeadlessAll()
			restoreKorbloxAll()
		end)

		pcall(function()
			if hookInstalled and oldNamecall and type(hookmetamethod) == "function" then
				hookmetamethod(game, "__namecall", oldNamecall)
			end
			hookInstalled = false; oldNamecall = nil
		end)

		pcall(function() setNoclip(false, true) end)
		pcall(function() cleanupFlyInstances() end)
		pcall(function() setOrbit(false, false, true) end)
		pcall(function() setTimeChanges(false) end)
		pcall(function() setSkyboxEnabled(false) end)
		pcall(function() setFullBright(false) end)
		pcall(function() setInvisWalls(false, true) end)
		pcall(function() clearWallConns() end)

		for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
		table.clear(conns)
		pcall(function() gui:Destroy() end)
	end

	syncAllSwitches()
end

if isUserBanned() then
	showBanScreen()
else
	launchMainScript()
end
