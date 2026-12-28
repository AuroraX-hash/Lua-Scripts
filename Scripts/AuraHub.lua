loadstring(game:HttpGet("https://raw.githubusercontent.com/scriptpastebin/Blox-Fruits/refs/heads/main/core.luau"))()

-- Aura Hub UI: WindUI behind the method names the script already uses
local window
do
	local WindUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"))()
	local HttpService = game:GetService("HttpService")
	local FILE = "AuraHub_BloxFruits.json"

	local saved = {}
	pcall(function()
		if isfile(FILE) then saved = HttpService:JSONDecode(readfile(FILE)) end
	end)

	local function save(key, value)
		saved[key] = value
		pcall(function() writefile(FILE, HttpService:JSONEncode(saved)) end)
	end

	local win = WindUI:CreateWindow({
		Title = "Aura Hub",
		Author = "Blox Fruits",
		Icon = "moon",
		Folder = "AuraHub",
		Theme = "Red",
		Size = UDim2.fromOffset(580, 460),
		ToggleKey = Enum.KeyCode.LeftControl,
		OpenButton = {
			Title = "Aura Hub",
			Enabled = true,
			Draggable = true,
			OnlyMobile = false,
			Color = ColorSequence.new(Color3.fromHex("#ff2d2d"), Color3.fromHex("#7a0000")),
		},
	})

	-- Starts from the saved value (or default), runs the callback once, saves later changes
	local function bind(key, default, callback)
		local value = saved[key]
		if value == nil then value = default end
		local last
		local function fire(v)
			if type(v) ~= "table" then
				if v == last then return end
				last = v
			end
			if callback then task.spawn(callback, v) end
		end
		return value, fire, function(v)
			save(key, v)
			fire(v)
		end
	end

	-- Multi-select result usable as a list (t[1]) and as a set (t.Z)
	local function selection(picked)
		local list, result = {}, {}
		for _, item in ipairs(picked or {}) do
			local name = type(item) == "table" and item.Title or item
			table.insert(list, name)
			table.insert(result, name)
			result[name] = true
		end
		return list, result
	end

	local function wrap(tab, tabName)
		local api = {}

		function api:AddSection(title)
			return tab:Section({ Title = title })
		end

		function api:AddParagraph(title, desc)
			return tab:Paragraph({ Title = title, Desc = desc or "" })
		end

		function api:AddButton(o)
			return tab:Button({ Title = o.Name or o.Title, Desc = o.Description, Callback = o.Callback })
		end

		function api:AddToggle(o)
			local name = o.Name or o.Title
			local default = o.Default
			if default == nil then default = o.Value or false end
			local value, fire, changed = bind(tabName .. "/" .. name, default, o.Callback)
			local element = tab:Toggle({ Title = name, Desc = o.Description, Value = value, Callback = changed })
			fire(value)
			return element
		end

		function api:AddSlider(o)
			local name = o.Name or o.Title
			local value, fire, changed = bind(tabName .. "/" .. name, o.Default or o.Min, o.Callback)
			local element = tab:Slider({
				Title = name,
				Desc = o.Description,
				Step = o.Increment or o.Rounding or 1,
				Value = { Min = o.Min, Max = o.Max, Default = value },
				Callback = function(v) changed(tonumber(v)) end,
			})
			fire(value)
			return element
		end

		function api:AddDropdown(o)
			local name = o.Name or o.Title
			local key = tabName .. "/" .. name
			local value, fire = bind(key, o.Default, o.Callback)
			local multi = o.MultiSelect == true

			local function apply(picked, store)
				local result = picked
				if multi then
					local list
					list, result = selection(picked)
					if store then save(key, list) end
				else
					if type(picked) == "table" then result = picked.Title end
					if store then save(key, result) end
				end
				if result ~= nil then fire(result) end
			end

			local element = tab:Dropdown({
				Title = name,
				Desc = o.Description,
				Values = o.Options or {},
				Value = value,
				Multi = multi,
				AllowNone = true,
				Callback = function(picked) apply(picked, true) end,
			})
			apply(value, false)
			return element
		end

		return api
	end

	window = {}

	function window:MakeTab(o)
		local icon = o.Icon == "Info" and "info" or o.Icon
		return wrap(win:Tab({ Title = o.Title, Icon = icon }), o.Title)
	end

	function window:Notify(o)
		WindUI:Notify({ Title = o.Title, Content = o.Content, Icon = "moon", Duration = o.Duration })
	end

	function window:SetUIScale(scale)
		win:SetUIScale(scale)
	end

	task.defer(function()
		pcall(function() win:SelectTab(1) end)
	end)
end

local tbl = {
	Info = window:MakeTab({ Title = "Info And Status", Icon = "Info" }),
	Christmas = window:MakeTab({ Title = "Christmas Event", Icon = "gift" }),
	Main = window:MakeTab({ Title = "Farming", Icon = "rbxassetid://7733960981" }),
	Settings = window:MakeTab({ Title = "Setting", Icon = "rbxassetid://7734053495" }),
	Fish = window:MakeTab({ Title = "Fishing", Icon = "rbxassetid://127664059821666" }),
	Quests = window:MakeTab({ Title = "Quest And Item", Icon = "rbxassetid://13075622619" }),
	SeaEvent = window:MakeTab({ Title = "Sea Event", Icon = "waves" }),
	Prehistoric = window:MakeTab({ Title = "Volcano Event", Icon = "tent" }),
	Race = window:MakeTab({ Title = "Mirage And Race", Icon = "rbxassetid://11162889532" }),
	Esp = window:MakeTab({ Title = "Stats And Esp", Icon = "rbxassetid://7040410130" }),
	Raids = window:MakeTab({ Title = "Fruit And Raid", Icon = "rbxassetid://11155986081" }),
	Combat = window:MakeTab({ Title = "Local Player", Icon = "rbxassetid://13075651575" }),
	Travel = window:MakeTab({ Title = "Teleport", Icon = "locate" }),
	Shop = window:MakeTab({ Title = "Shopping", Icon = "rbxassetid://6031265976" }),
	Misc = window:MakeTab({ Title = "Miscellaneous", Icon = "rbxassetid://10709783577" }),
}

tbl.Info:AddSection("Status Server")

tbl.Info:AddButton({
	Name = "Discord Community",
	Description = "Copy link discord community",
	Callback = function()
		setclipboard("https://discord.gg/SE3Fg6nfWD")
		game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Discord Community", Text = "Link discord copied successfully!", Duration = 5 })
	end,
})

local paragraph = tbl.Info:AddParagraph("Game Time", "")

UpdateGameTime = function()
	local n = math.floor(workspace.DistributedGameTime + 0.5)
	paragraph:SetDesc(math.floor(n / 3600) % 24 .. " Hour (h) " .. math.floor(n / 60) % 60 .. " Minute (m) " .. math.floor(n / 1) % 60 .. " Second (s)")
end

spawn(function()
	while true do
		UpdateGameTime()
		wait(1)
	end
end)

do
	local paragraph2 = tbl.Info:AddParagraph("Mirage Island", "Status: ")
	local str = ""

	spawn(function()
		pcall(function()
			while true do
				wait(1)
				local status

				if game.Workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") ~= nil then
					status = "✅"
				else
					status = "❌"
				end

				if status ~= str then
					paragraph2:SetDesc("Status: " .. status)
					str = status
				end
			end
		end)
	end)
end

do
	local paragraph2 = tbl.Info:AddParagraph("Kitsune Island", "Status: ")
	local str = ""

	spawn(function()
		while task.wait(1) do
			pcall(function()
				local status

				if game:GetService("Workspace").Map:FindFirstChild("KitsuneIsland") then
					status = "✅"
				else
					status = "❌"
				end

				if status ~= str then
					paragraph2:SetDesc("Status: " .. status)
					str = status
				end
			end)
		end
	end)
end

do
	local paragraph2 = tbl.Info:AddParagraph("Prehistoric Island", "Status: ")
	local str = ""

	task.spawn(function()
		while task.wait(1) do
			pcall(function()
				local status

				if game.Workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") then
					status = "✅"
				else
					status = "❌"
				end

				if status ~= str then
					paragraph2:SetDesc("Status: " .. status)
					str = status
					return
				end
			end)
		end
	end)
end

do
	local paragraph2 = tbl.Info:AddParagraph("Frozen Dimension", "Status: ")
	local str = ""

	spawn(function()
		while wait(1) do
			pcall(function()
				local status

				if game.Workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
					status = "✅"
				else
					status = "❌"
				end

				if status ~= str then
					paragraph2:SetDesc("Status: " .. status)
					str = status
					return
				end
			end)
		end
	end)
end

do
	local paragraph2 = tbl.Info:AddParagraph("Rip Indra", "Status: ")
	local str = ""

	spawn(function()
		while wait(1) do
			pcall(function()
				local status

				if game:GetService("ReplicatedStorage"):FindFirstChild("rip_indra True Form") then
					status = "✅"
				elseif game:GetService("Workspace").Enemies:FindFirstChild("rip_indra") then
					status = "✅"
				else
					status = "❌"
				end

				if status ~= str then
					paragraph2:SetDesc("Status: " .. status)
					str = status
				end
			end)
		end
	end)
end

do
	local paragraph2 = tbl.Info:AddParagraph("Dough King", "Status: ")
	local str = ""

	spawn(function()
		while wait(1) do
			pcall(function()
				local status

				if game:GetService("ReplicatedStorage"):FindFirstChild("Dough King") then
					status = "✅"
				elseif game:GetService("Workspace").Enemies:FindFirstChild("Dough King") then
					status = "✅"
				else
					status = "❌"
				end

				if status ~= str then
					paragraph2:SetDesc("Status: " .. status)
					str = status
				end
			end)
		end
	end)
end

local paragraph2 = tbl.Info:AddParagraph("Full Moon", "")

task.spawn(function()
	while task.wait(1) do
		pcall(function()
			local moonTextureId = game:GetService("Lighting").Sky.MoonTextureId
			local str

			if moonTextureId ~= "http://www.roblox.com/asset/?id=9709149431" then
				if moonTextureId ~= "http://www.roblox.com/asset/?id=9709149052" then
					if moonTextureId ~= "http://www.roblox.com/asset/?id=9709143733" then
						if moonTextureId ~= "http://www.roblox.com/asset/?id=9709150401" then
							str = "Moon: 0/5"

							if moonTextureId == "http://www.roblox.com/asset/?id=9709149680" then
								str = "Moon: 1/5"
							end
						else
							str = "Moon: 2/5"
						end
					else
						str = "Moon: 3/5"
					end
				else
					str = "Moon: 4/5"
				end
			else
				str = "Moon: 5/5 (Full Moon) ✅"
			end

			paragraph2:SetDesc(str)
		end)
	end
end)

local paragraph3 = tbl.Info:AddParagraph("Legendary Sword", "Status: ")

spawn(function()
	while wait(5) do
		pcall(function()
			local list = {}

			for _, item in ipairs({ "Shizu", "Saishi", "Oroshi" }) do
				if GetWP(item) then
					table.insert(list, item .. " ✅")
				end
			end

			local v = paragraph3
			local setDesc = paragraph3.SetDesc
			local str

			if not (#list > 0) then
				str = "Not Found"
			else
				str = table.concat(list, ", ")

				if not str then
					str = "Not Found"
					setDesc(v, str)
					return
				end
			end

			setDesc(v, str)
		end)
	end
end)

local paragraph4 = tbl.Info:AddParagraph("Cake Prince", "")

spawn(function()
	while wait(1) do
		local ok, result = pcall(function()
			return game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("CakePrinceSpawner")
		end)

		local str = "Cake Prince: ✅"

		if ok then
			str = "Cake Prince: ✅"

			if type(result) == "string" then
				str = "Cake Prince: ✅"

				if string.len(result) >= 86 then
					str = "Killed: " .. string.sub(result, 39, 41)
				end
			end
		end

		paragraph4:SetDesc(str)
	end
end)

local paragraph5 = tbl.Info:AddParagraph("Bone", "")

spawn(function()
	while wait(1) do
		pcall(function()
			local response = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Check")
			paragraph5:SetDesc("You Have: " .. tostring(response) .. " Bones")
		end)
	end
end)

WeaponDropdown = tbl.Main:AddDropdown({
	Name = "Select Weapon",
	Options = { "Melee", "Sword", "Blox Fruit", "Gun" },
	Default = "Melee",
	Callback = function(chooseWP)
		_G.ChooseWP = chooseWP
	end,
})

tbl.Main:AddDropdown({
	Name = "UI Scale",
	Options = { "Small", "Normal", "Big" },
	Default = "Normal",
	Callback = function(key)
		window:SetUIScale(({ Small = 0.8, Normal = 1, Big = 1.2 })[key])
	end,
})

tbl.Main:AddSection("Farming")

FarmLevel = tbl.Main:AddToggle({
	Name = "Auto Farm Level",
	Description = "",
	Default = false,
	Callback = function(level)
		_G.Level = level
		if level then
			return
		end
		alreadyTeleported = false
		teleporting = false
	end,
})

ClosetMons = tbl.Main:AddToggle({
	Name = "Auto Farm Nearest",
	Description = "",
	Default = false,
	Callback = function(autoFarmNear)
		_G.AutoFarmNear = autoFarmNear
	end,
})

FactoryRaids = tbl.Main:AddToggle({
	Name = "Auto Factory Raid",
	Description = "",
	Default = false,
	Callback = function(autoFactory)
		_G.AutoFactory = autoFactory
	end,
})

CastleRaids = tbl.Main:AddToggle({
	Name = "Auto Pirate Raid",
	Description = "",
	Default = false,
	Callback = function(autoRaidCastle)
		_G.AutoRaidCastle = autoRaidCastle
	end,
})

Ecto = tbl.Main:AddToggle({
	Name = "Auto Farm Ectoplasm",
	Description = "",
	Default = false,
	Callback = function(autoEctoplasm)
		_G.AutoEctoplasm = autoEctoplasm
	end,
})

tbl.Main:AddSection("Chest")

ChestTW = tbl.Main:AddToggle({
	Name = "Auto Farm Chest",
	Description = "",
	Default = false,
	Callback = function(autoFarmChest)
		_G.AutoFarmChest = autoFarmChest
	end,
})

ChestBP = tbl.Main:AddToggle({
	Name = "Auto Chest Bypass",
	Description = "",
	Default = false,
	Callback = function(autoChestBP)
		_G.AutoChestBP = autoChestBP

		if autoChestBP then
			local localPlayer = game:GetService("Players").LocalPlayer
			local flag = false
			local list = {}
			local flag2 = true

			local function fn()
				if not localPlayer.Character then
					localPlayer.CharacterAdded:Wait()
				end

				localPlayer.Character:WaitForChild("HumanoidRootPart")
				return localPlayer.Character
			end

			local function fn2()
				if flag2 then
					flag2 = false

					for _, descendant in pairs(game:GetDescendants()) do
						if descendant.Name:find("Chest") and descendant.ClassName == "Part" then
							table.insert(list, descendant)
						end
					end
				end

				local list2 = {}

				for _, value in pairs(list) do
					if value:FindFirstChild("TouchInterest") then
						table.insert(list2, value)
					end
				end

				local lowerTorso = fn().LowerTorso

				table.sort(list2, function(a, b)
					return (lowerTorso.Position - a.Position).Magnitude < (lowerTorso.Position - b.Position).Magnitude
				end)

				return list2
			end

			local function fn3()
				if flag then
					return
				end
				flag = true

				task.spawn(function()
					while _G.AutoChestBP and localPlayer.Character and localPlayer.Character.Parent do
						local v = fn2()

						if #v > 0 then
							fn().HumanoidRootPart.CFrame = v[1].CFrame
						end

						task.wait(0.1)
					end

					flag = false
				end)
			end

			localPlayer.CharacterAdded:Connect(function()
				fn()
				task.wait(0.5)

				if _G.AutoChestBP then
					fn3()
				end
			end)

			fn3()
		end
	end,
})

StopI = tbl.Main:AddToggle({
	Name = "Stop Farm for FOD & Chalice",
	Description = "",
	Default = true,
	Callback = function(stopWhenChalice)
		_G.StopWhenChalice = stopWhenChalice
	end,
})

tbl.Main:AddSection("Berry")

Berry = tbl.Main:AddToggle({
	Name = "Auto Farm Berry",
	Description = "",
	Default = false,
	Callback = function(autoBerry)
		_G.AutoBerry = autoBerry
	end,
})

BerryH = tbl.Main:AddToggle({
	Name = "Auto Farm Berry + Hop",
	Description = "",
	Default = false,
	Callback = function(autoBerryH)
		_G.AutoBerryH = autoBerryH
	end,
})

tbl.Main:AddSection("Farm Mob")
local str, str2

if World1 then
	str = "Snow Bandit"
	str2 = "Snowman"

	tbl.Main:AddDropdown({
		Name = "Select Mob",
		Default = Bandit,
		Options = {
			"Bandit",
			"Monkey",
			"Gorilla",
			"Pirate",
			"Brute",
			"Desert Bandit",
			"Desert Officer",
			str,
			str2,
			"Chief Petty Officer",
			"Sky Bandit",
			"Dark Master",
			"Toga Warrior",
			"Gladiator",
			"Military Soldier",
			"Military Spy",
			"Fishman Warrior",
			"Fishman Commando",
			"God's Guard",
			"Shanda",
			"Royal Squad",
			"Royal Soldier",
			"Galley Pirate",
			"Galley Captain",
		},
		Callback = function(selectMob)
			getgenv().SelectMob = selectMob
		end,
	})
end

if World2 then
	tbl.Main:AddDropdown({
		Name = "Select Mob",
		Default = Raider,
		Options = {
			"Raider",
			"Mercenary",
			"Swan Pirate",
			"Factory Staff",
			"Marine Lieutenant",
			"Marine Captain",
			"Zombie",
			"Vampire",
			"Snow Trooper",
			"Winter Warrior",
			"Lab Subordinate",
			"Horned Warrior",
			"Magma Ninja",
			"Lava Pirate",
			"Ship Deckhand",
			"Ship Engineer",
			"Ship Steward",
			"Ship Officer",
			"Arctic Warrior",
			"Snow Lurker",
			"Sea Soldier",
			"Water Fighter",
		},
		Callback = function(selectMob)
			getgenv().SelectMob = selectMob
		end,
	})
end

if World3 then
	str = "Fishman Raider"
	str2 = "Fishman Captain"

	tbl.Main:AddDropdown({
		Name = "Select Mob",
		Options = {
			"Pirate Millionaire",
			"Dragon Crew Warrior",
			"Dragon Crew Archer",
			"Female Islander",
			"Giant Islander",
			"Marine Commodore",
			"Marine Rear Admiral",
			str,
			str2,
			"Forest Pirate",
			"Mythological Pirate",
			"Jungle Pirate",
			"Musketeer Pirate",
			"Reborn Skeleton",
			"Living Zombie",
			"Demonic Soul",
			"Posessed Mummy",
			"Peanut Scout",
			"Peanut President",
			"Ice Cream Chef",
			"Ice Cream Commander",
			"Cookie Crafter",
			"Cake Guard",
			"Baking Staff",
			"Head Baker",
			"Cocoa Warrior",
			"Chocolate Bar Battler",
			"Sweet Thief",
			"Candy Rebel",
			"Candy Pirate",
			"Snow Demon",
			"Isle Outlaw",
			"Island Boy",
			"Sun-kissed Warrior",
			"Isle Champion",
		},
		Callback = function(selectMob)
			getgenv().SelectMob = selectMob
		end,
	})
end

tbl.Main:AddToggle({
	Name = "Auto Farm Mob",
	Default = false,
	Callback = function(autoKillMob)
		_G.AutoKillMob = autoKillMob
	end,
})

tbl.Main:AddSection("Farm Island")
local v

do
	local main = tbl.Main
	local v2 = main
	local addDropdown = main.AddDropdown
	local options = { Name = "Select Island" }

	local function fn()
		local list = {}
		local v3 = pairs
		local island = Core.Island or {}

		for k in v3(island) do
			table.insert(list, k)
		end

		table.sort(list)
		return list, 145501745
	end

	local options2
	options2, v = fn()
	options.Options = options2

	options.Callback = function(selectIsland)
		_G.SelectIsland = selectIsland
	end

	addDropdown(v2, options)
end

tbl.Main:AddToggle({
	Name = "Auto Farm Island",
	Default = false,
	Callback = function(autoFarmIsland)
		_G.AutoFarmIsland = autoFarmIsland
	end,
})

tbl.Main:AddSection("Elite Hunter")
local paragraph6 = tbl.Main:AddParagraph("Elite Hunter", "Status: ❌ | Killed: 0")

spawn(function()
	while wait(1) do
		local str3

		if game:GetService("ReplicatedStorage"):FindFirstChild("Diablo") then
			str3 = "✅"
		elseif game:GetService("ReplicatedStorage"):FindFirstChild("Deandre") then
			str3 = "✅"
		elseif game:GetService("ReplicatedStorage"):FindFirstChild("Urban") then
			str3 = "✅"
		elseif game:GetService("Workspace").Enemies:FindFirstChild("Diablo") then
			str3 = "✅"
		elseif game:GetService("Workspace").Enemies:FindFirstChild("Deandre") then
			str3 = "✅"
		elseif game:GetService("Workspace").Enemies:FindFirstChild("Urban") then
			str3 = "✅"
		else
			str3 = "❌"
		end

		local ok, result = pcall(function()
			return replicated.Remotes.CommF_:InvokeServer("EliteHunter", "Progress")
		end)

		local v2 = tostring

		if not (ok and result) then
			result = 0
		end

		paragraph6:SetDesc("Status: " .. str3 .. " | Killed: " .. v2(result))
	end
end)

EliteQ = tbl.Main:AddToggle({
	Name = "Auto Farm Elite Hunter",
	Description = "",
	Default = false,
	Callback = function(farmEliteHunt)
		_G.FarmEliteHunt = farmEliteHunt
	end,
})

EliteH = tbl.Main:AddToggle({
	Name = "Auto Farm Elite Hunter + Hop",
	Description = "",
	Default = false,
	Callback = function(farmEliteH)
		_G.FarmEliteH = farmEliteH
	end,
})

tbl.Main:AddSection("Rip Indra")

tbl.Main:AddToggle({
	Name = "Auto Farm Rip Indra",
	Description = "",
	Default = false,
	Callback = function(autoRipIngay)
		_G.AutoRipIngay = autoRipIngay
	end,
})

tbl.Main:AddToggle({
	Name = "Auto Unlocked Haki",
	Description = "",
	Default = false,
	Callback = function(autoUnHaki)
		_G.AutoUnHaki = autoUnHaki
	end,
})

tbl.Main:AddSection("Cake Prince")
local paragraph7 = tbl.Main:AddParagraph("Cake Princes", "")

spawn(function()
	while wait(0.2) do
		pcall(function()
			local v2 = string.match(replicated.Remotes.CommF_:InvokeServer("CakePrinceSpawner"), "%d+")

			if v2 then
				paragraph7:SetDesc("Killed : " .. (500 - tonumber(v2) or 0))
			end
		end)
	end
end)

Cake = tbl.Main:AddToggle({
	Name = "Auto Farm Cake Prince",
	Description = "",
	Default = false,
	Callback = function(autoCakePrince)
		_G.Auto_Cake_Prince = autoCakePrince
	end,
})

CakeQ = tbl.Main:AddToggle({
	Name = "Accept Quests",
	Description = "",
	Default = false,
	Callback = function(acceptQuestC)
		_G.AcceptQuestC = acceptQuestC
	end,
})

CakeSM = tbl.Main:AddToggle({
	Name = "Auto Summon Cake Prince",
	Description = "",
	Default = false,
	Callback = function(autoSpawnCP)
		_G.AutoSpawnCP = autoSpawnCP
	end,
})

tbl.Main:AddToggle({
	Name = "Auto Farm Dough King",
	Default = false,
	Callback = function(autoAttackDoughKing)
		_G.AutoAttackDoughKing = autoAttackDoughKing
	end,
})

tbl.Main:AddToggle({
	Name = "Auto Farm Dough King Fully",
	Default = false,
	Callback = function(autoDoughKing)
		_G.AutoDoughKing = autoDoughKing
	end,
})

tbl.Main:AddToggle({
	Name = "Auto Farm Dough King + Hop",
	Default = false,
	Callback = function(autoHopDough)
		_G.AutoHop_Dough = autoHopDough
	end,
})

tbl.Main:AddSection("Bone")
local paragraph8 = tbl.Main:AddParagraph("Bones", "")

spawn(function()
	while wait(1) do
		pcall(function()
			local response = game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("Bones", "Check")
			paragraph8:SetDesc("Bones : " .. tostring(response))
		end)
	end
end)

tbl.Main:AddToggle({
	Name = "Auto Farm Bone",
	Description = "",
	Default = false,
	Callback = function(autoFarmBone)
		_G.AutoFarm_Bone = autoFarmBone
	end,
})

BoneQ = tbl.Main:AddToggle({
	Name = "Accept Quests",
	Description = "",
	Default = false,
	Callback = function(acceptQuestB)
		_G.AcceptQuestB = acceptQuestB
	end,
})

RanBone = tbl.Main:AddToggle({
	Name = "Auto Random Bones",
	Description = "",
	Default = false,
	Callback = function(autoRandomBone)
		_G.Auto_Random_Bone = autoRandomBone
	end,
})

tbl.Main:AddToggle({
	Name = "Auto Soul Reaper",
	Description = "",
	Default = false,
	Callback = function(autoHytHallow)
		_G.AutoHytHallow = autoHytHallow
	end,
})

Lucky = tbl.Main:AddToggle({
	Name = "Auto Try Luck Gravestone",
	Description = "",
	Default = false,
	Callback = function(tryLucky)
		_G.TryLucky = tryLucky
	end,
})

Pray = tbl.Main:AddToggle({
	Name = "Auto Pray Gravestone",
	Description = "",
	Default = false,
	Callback = function(praying)
		_G.Praying = praying
	end,
})

tbl.Main:AddSection("Tyrant of the Skies")
local paragraph9 = tbl.Main:AddParagraph("Boss Spawn", "")

spawn(function()
	pcall(function()
		while wait(1) do
			if workspace.Enemies:FindFirstChild("Tyrant of the Skies") then
				paragraph9:SetDesc("✅")
			else
				paragraph9:SetDesc("❌")
			end
		end
	end)
end)

local paragraph10 = tbl.Main:AddParagraph("Check Status Eyes", "")

task.spawn(function()
	local flag = false

	while task.wait(1) do
		local ok, result, result2 = pcall(Check_Eye)

		if ok then
			paragraph10:SetDesc("Eyes: " .. result .. "/4")

			if result2 then
				flag = flag or true
			else
				flag = false
			end
		end
	end
end)

FarmTyrant = tbl.Main:AddToggle({
	Name = "Auto Farm Tyrant of the Skies",
	Description = "",
	Default = false,
	Callback = function(farmTyrant)
		_G.FarmTyrant = farmTyrant
	end,
})

FarmPhaBinh = tbl.Main:AddToggle({
	Name = "Auto Summon Tyrant of the Skies",
	Description = "",
	Default = false,
	Callback = function(farmPhaBinh)
		_G.FarmPhaBinh = farmPhaBinh
	end,
})

tbl.Main:AddSection("Material")

Test = tbl.Main:AddDropdown({
	Name = "Select Material",
	Description = "",
	Options = MaterialList,
	Callback = function(selectMaterial)
		getgenv().SelectMaterial = selectMaterial
	end,
})

local v2

do
	local main = tbl.Main
	local addToggle = main.AddToggle
	local options = { Name = "Auto Farm Material", Description = "", Default = false }
	v2 = bit32.bxor(v, 206900763)
	local v3 = v2

	local function callback(autoMaterial)
		local v4 = getgenv

		if bit32.bxor(v3, 448683908) ~= 415038592 then
			v3 = bit32.bxor(v3, 636491741)
		end

		v4().AutoMaterial = autoMaterial
	end

	v3 = bit32.bxor(v3, 117146414)
	options.Callback = callback
	Toggle = addToggle(main, options)
end

tbl.Main:AddSection("Boss")

BossDropdown = tbl.Main:AddDropdown({
	Name = "Select Boss",
	Description = "",
	Options = BossList,
	Callback = function(findBoss)
		_G.FindBoss = findBoss
	end,
})

FarmBoss = tbl.Main:AddToggle({
	Name = "Auto Farm Boss",
	Description = "",
	Default = false,
	Callback = function(farmBoss)
		_G.FarmBoss = farmBoss
	end,
})

BossQ = tbl.Main:AddToggle({
	Name = "Accept Quests",
	Description = "",
	Default = true,
	Callback = function(acceptQuestBoss)
		_G.AcceptQuestBoss = acceptQuestBoss
	end,
})

FarmAllBoss = tbl.Main:AddToggle({
	Name = "Auto Farm All Boss",
	Default = false,
	Callback = function(autoFarmAllBoss)
		_G.AutoFarmAllBoss = autoFarmAllBoss
	end,
})

tbl.Main:AddSection("Mastery")

tbl.Main:AddDropdown({
	Name = "Choose Island",
	Description = "",
	Options = { "Cake", "Bone" },
	Default = Bone,
	Callback = function(arg)
		SelectIsland = arg
	end,
})

tbl.Main:AddSlider({
	Title = "NPC Health % Switch to Weapon",
	Description = "Switches to mastery weapon moves when NPC HP drops below this percent",
	Min = 10,
	Max = 95,
	Default = 70,
	Callback = function(masteryHealthPct)
		_G.MasteryHealthPct = masteryHealthPct
	end,
})

tbl.Main:AddDropdown({
	Name = "Select Skills",
	Description = "Select which skills to spam (locked skills are auto-skipped)",
	Options = { "Z", "X", "C", "V", "F", "Y" },
	Default = { "Z", "X", "C", "V", "F" },
	MultiSelect = true,
	Callback = function(selectedMasterySkills)
		_G.SelectedMasterySkills = selectedMasterySkills
	end,
})

tbl.Main:AddToggle({
	Name = "Auto Mastery Fruits",
	Description = "",
	Default = false,
	Callback = function(farmMasteryDev)
		_G.FarmMastery_Dev = farmMasteryDev
	end,
})

tbl.Main:AddToggle({
	Name = "Auto Mastery Gun",
	Description = "",
	Default = false,
	Callback = function(farmMasteryG)
		_G.FarmMastery_G = farmMasteryG
	end,
})

tbl.Main:AddToggle({
	Name = "Auto Mastery All Sword",
	Description = "",
	Default = false,
	Callback = function(farmMasteryS)
		_G.FarmMastery_S = farmMasteryS
	end,
})

tbl.Settings:AddSection("Setting")

Initialize = tbl.Settings:AddToggle({
	Name = "Fast Attack",
	Description = "",
	Default = true,
	Callback = function(seriality)
		_G.Seriality = seriality
	end,
})

Bringmob = tbl.Settings:AddToggle({
	Name = "Bring Mobs",
	Description = "",
	Default = true,
	Callback = function(arg)
		_B = arg
	end,
})

tbl.Settings:AddToggle({
	Name = "Auto Hop Server with time",
	Default = false,
	Callback = function(autoHopServer)
		_G.AutoHopServer = autoHopServer
		if autoHopServer then
			return
		end
		_G.HopTimer = nil
	end,
})

tbl.Settings:AddSlider({
	Name = "Hop Delay (Minutes)",
	Min = 5,
	Max = 120,
	Default = 30,
	Increment = 1,
	Callback = function(arg)
		_G.HopDelay = arg * 60
	end,
})

tbl.Settings:AddToggle({
	Name = "Auto Set Spawn Point",
	Default = false,
	Callback = function(set)
		getgenv().Set = set

		if set then
			pcall(function()
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SetSpawnPoint")
			end)
		end
	end,
})

BusuAura = tbl.Settings:AddToggle({
	Name = "Auto Turn on Buso",
	Description = "",
	Default = true,
	Callback = function(arg)
		Boud = arg
	end,
})

tbl.Settings:AddToggle({
	Name = "Auto Haki Observation",
	Default = false,
	Callback = function(observation)
		getgenv().Observation = observation
	end,
})

RaceV3Aura = tbl.Settings:AddToggle({
	Name = "Auto Turn on Race V3",
	Description = "",
	Default = false,
	Flag = "AutoTurnonRaceV3",
	Callback = function(raceClickAutov3)
		_G.RaceClickAutov3 = raceClickAutov3
	end,
})

RaceV4Aura = tbl.Settings:AddToggle({
	Name = "Auto Turn on Race V4",
	Description = "",
	Default = false,
	Callback = function(raceClickAutov4)
		_G.RaceClickAutov4 = raceClickAutov4
	end,
})

RandomAround = tbl.Settings:AddToggle({
	Name = "Auto Turn on Spin  xyz",
	Description = "",
	Default = false,
	Callback = function(arg)
		RandomCFrame = arg
	end,
})

SafeModes = tbl.Settings:AddToggle({
	Name = "Safe Mode",
	Description = "",
	Default = false,
	Callback = function(safemode)
		_G.Safemode = safemode
	end,
})

DisableHitVFX = tbl.Settings:AddToggle({
	Name = "Remove Hit VFX",
	Description = "Removes slash and sword visual effects for better visibility",
	Default = false,
	Callback = function(destroyHit)
		_G.DestroyHit = destroyHit
	end,
})

RmvVFX = tbl.Settings:AddToggle({
	Name = "Remove Death & Respawned VFX",
	Description = "",
	Default = false,
	Callback = function(arg)
		RDeath = arg
	end,
})

DisblesNotify = tbl.Settings:AddToggle({
	Name = "Disable Notify",
	Description = "",
	Default = false,
	Callback = function(arg)
		RemoveDamage = arg
	end,
})

tbl.Settings:AddToggle({
	Name = "Anti AFK",
	Default = true,
	Callback = function(arg)
		if arg then
			local VirtualUser = game:GetService("VirtualUser")

			repeat
				wait()
			until game:IsLoaded()

			game:GetService("Players").LocalPlayer.Idled:Connect(function()
				VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
				wait(1)
				VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
			end)
		end
	end,
})

local n = 495816157 + v

tbl.Settings:AddToggle({
	Name = "Auto Anti - Admin Join Server",
	Description = "",
	Default = true,
	Callback = function(hopServerAdmin)
		getgenv().HopServerAdmin = hopServerAdmin
	end,
})

tbl.Settings:AddToggle({
	Name = "No Clip",
	Default = false,
	Callback = function(noClip)
		getgenv().NoClip = noClip
	end,
})

tbl.Fish:AddSection("Fishing")

tbl.Fish:AddDropdown({
	Name = "Select Fishing Rod",
	Description = "",
	Options = { "Fishing Rod", "Gold Rod", "Shark Rod", "Shell Rod", "Treasure Rod" },
	Default = "Fishing Rod",
	Callback = function(selectedRod)
		_G.SelectedRod = selectedRod
	end,
})

BaitDropdown = tbl.Fish:AddDropdown({
	Name = "Select Bait",
	Description = "",
	Options = {
		"Basic Bait",
		"Kelp Bait",
		"Good Bait",
		"Abyssal Bait",
		"Frozen Bait",
		"Epic Bait",
		"Carnivore Bait",
	},
	Default = "Basic Bait",
	Callback = function(selectedBait)
		_G.SelectedBait = selectedBait

		if _G.AutoBuyBait then
			pcall(function()
				Remotes.RFCraft:InvokeServer("Craft", _G.SelectedBait, {})
			end)
		end
	end,
})

do
	local tbl2 = {
		Name = "Auto Buy Bait",
		Description = "",
		Default = false,
		Callback = function(autoBuyBait)
			_G.AutoBuyBait = autoBuyBait

			if autoBuyBait then
				pcall(function()
					Remotes.RFCraft:InvokeServer("Craft", _G.SelectedBait, {})
				end)
			end
		end,
	}

	BuyBaitToggle = tbl.Fish:AddToggle(tbl2)
	local fish = tbl.Fish

	if n + 171970062 ~= 365929013 then
		FishingToggle = fish:AddToggle({
			Name = "Auto Fishing",
			Description = "",
			Default = false,
			Callback = function(autoFishing)
				_G.AutoFishing = autoFishing
			end,
		})

		n = bit32.bxor(n, v)

		SellFishToggle = tbl.Fish:AddToggle({
			Name = "Auto Sell Fish",
			Description = "",
			Default = false,
			Callback = function(autoSellFish)
				_G.AutoSellFish = autoSellFish

				if autoSellFish then
					pcall(function()
						Remotes.RFJobsRemoteFunction:InvokeServer("FishingNPC", "SellFish")
					end)
				end
			end,
		})

		local fish2 = tbl.Fish
		local addToggle = fish2.AddToggle
		local options = { Name = "Auto Quest Fishing", Description = "", Default = false }
		local v3 = bit32.bxor(n, 574222690)

		local function callback(autoFishingQuest)
			_G.AutoFishingQuest = autoFishingQuest
			if v3 + 289078086 ~= 45038076 then
				return
			end
			v3 = bit32.bxor(v3, 1677322701)
		end

		local v4 = bit32.bxor(v, 490029953)
		v3 = bit32.bxor(v3, v4)
		options.Callback = callback
		FishingQ = addToggle(fish2, options)

		QuestToggle = tbl.Fish:AddToggle({
			Name = "Auto Complete Quest",
			Description = "",
			Default = false,
			Callback = function(autoQuestComplete)
				_G.AutoQuestComplete = autoQuestComplete

				if autoQuestComplete then
					pcall(function()
						Remotes.RFJobsRemoteFunction:InvokeServer("FishingNPC", "FinishQuest")
					end)
				end
			end,
		})

		SpamSkillZ = tbl.Fish:AddToggle({
			Name = "Auto Spam Skill Z",
			Description = "",
			Default = false,
			Callback = function(autoSkillZ)
				_G.AutoSkillZ = autoSkillZ
			end,
		})

		TravelDress = tbl.Quests:AddToggle({
			Name = "Auto Quest Sea 2",
			Description = "",
			Default = false,
			Callback = function(travelDres)
				_G.TravelDres = travelDres
			end,
		})

		Zou = tbl.Quests:AddToggle({
			Name = "Auto Quest Sea 3",
			Description = "",
			Default = false,
			Callback = function(autoZou)
				_G.AutoZou = autoZou
			end,
		})

		tbl.Quests:AddSection("Tushita + Yama")

		Q = tbl.Quests:AddToggle({
			Name = "Auto Tushita Sword",
			Description = "",
			Default = false,
			Callback = function(autoTushita)
				_G.Auto_Tushita = autoTushita
			end,
		})

		Q = tbl.Quests:AddToggle({
			Name = "Auto Yama Sword",
			Description = "",
			Default = false,
			Callback = function(autoYama)
				_G.Auto_Yama = autoYama
			end,
		})

		tbl.Quests:AddSection("Skull Guitar")
		local paragraph11 = tbl.Quests:AddParagraph("Skull Guitar Quests", "")

		spawn(function()
			while wait(0.2) do
				pcall(function()
					if Quest1 == true then
						paragraph11:SetDesc("Quest Number : Quest1")
						return
					end

					if Quest2 ~= true then
						if Quest3 ~= true then
							if Quest4 ~= true then
								if GetWP("Skull Guitar") then
									paragraph11:SetDesc("Quest Number : Collect!!")
									return
								end
								paragraph11:SetDesc("Quest Number : No Quest!!")
								return
							end

							paragraph11:SetDesc("Quest Number : Quest4")
							return
						end

						paragraph11:SetDesc("Quest Number : Quest3")
						return
					end

					paragraph11:SetDesc("Quest Number : Quest2")
				end)
			end
		end)

		tbl.Quests:AddToggle({
			Name = "Auto Skull Guitar",
			Description = "",
			Default = false,
			Callback = function(autoSoulGuitar)
				_G.Auto_Soul_Guitar = autoSoulGuitar
			end,
		})

		tbl.Quests:AddToggle({
			Name = "Auto Farm Material Skull Guitar",
			Description = "",
			Default = false,
			Callback = function(autoMatSoul)
				_G.AutoMatSoul = autoMatSoul
			end,
		})

		tbl.Quests:AddSection("Cursed Dual Katana")
		local paragraph12 = tbl.Quests:AddParagraph("Number Cursed Dual Katana quests", "Quest Numbers :")

		spawn(function()
			while wait(0.2) do
				if QuestYama_1 ~= true then
					if QuestYama_2 ~= true then
						if QuestYama_3 ~= true then
							if QuestTushita_1 ~= true then
								if QuestTushita_2 ~= true then
									if GetWP("Cursed Dual Katana") then
										paragraph12:SetDesc("Quest Numbers : CDK done!!")
									end
								else
									paragraph12:SetDesc("Quest Numbers : tushita quest 2")
								end
							else
								paragraph12:SetDesc("Quest Numbers : tushita quest 1")
							end
						else
							paragraph12:SetDesc("Quest Numbers : yama quest 3")
						end
					else
						paragraph12:SetDesc("Quest Numbers : yama quest 2")
					end
				else
					paragraph12:SetDesc("Quest Numbers : yama quest 1")
				end
			end
		end)

		Q = tbl.Quests:AddToggle({
			Name = "Auto Get CDK Last Quest",
			Description = "",
			Default = false,
			Callback = function(cdk)
				_G.CDK = cdk
			end,
		})

		Q = tbl.Quests:AddToggle({
			Name = "Auto Yama CDK",
			Description = "",
			Default = false,
			Callback = function(cdkYm)
				_G.CDK_YM = cdkYm
			end,
		})

		Q = tbl.Quests:AddToggle({
			Name = "Auto Tushita CDK",
			Description = "",
			Default = false,
			Callback = function(cdkTs)
				_G.CDK_TS = cdkTs
			end,
		})

		tbl.Quests:AddSection("True Triple Katana")

		tbl.Quests:AddButton({
			Name = "Buy Legendary Sword",
			Description = "",
			Callback = function()
				replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "1")
				replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "2")
				replicated.Remotes.CommF_:InvokeServer("LegendarySwordDealer", "3")
			end,
		})

		tbl.Quests:AddButton({
			Name = "Buy True Triple Katana Sword",
			Description = "",
			Callback = function()
				replicated.Remotes.CommF_:InvokeServer("MysteriousMan", "2")
			end,
		})

		Q = tbl.Quests:AddToggle({
			Name = "Tween to Legendary Sword Dealer",
			Description = "",
			Default = false,
			Callback = function(tpLgS)
				_G.Tp_LgS = tpLgS
			end,
		})

		tbl.Quests:AddSection("Rengoku")
		local quests = tbl.Quests
		str = quests
		tbl2 = quests.AddToggle

		str2 = {
			Name = "Auto Rengoku Sword",
			Description = "",
			Default = false,
			Callback = function(iceBossRen)
				_G.IceBossRen = iceBossRen
			end,
		}
	end

	Q = tbl2(str, str2)
end

Q = tbl.Quests:AddToggle({
	Name = "Auto Key Rengoku",
	Description = "",
	Default = false,
	Callback = function(keysRen)
		_G.KeysRen = keysRen
	end,
})

tbl.Quests:AddSection("Sword")
local v3, v4

do
	local n2 = 545274618 + n

	Q = tbl.Quests:AddToggle({
		Name = "Auto Pole V1",
		Description = "",
		Default = false,
		Callback = function(autoPole)
			_G.AutoPole = autoPole
		end,
	})

	Q = tbl.Quests:AddToggle({
		Name = "Auto Pole V2",
		Description = "",
		Default = false,
		Callback = function(autoPoleV2)
			_G.AutoPoleV2 = autoPoleV2
		end,
	})

	tbl.Quests:AddToggle({
		Name = "Auto Saw Sword",
		Description = "",
		Default = false,
		Callback = function(autoSaw)
			_G.AutoSaw = autoSaw
		end,
	})

	v3 = bit32.bxor(268994680, n2)

	Q = tbl.Quests:AddToggle({
		Name = "Auto Saber Sword",
		Description = "",
		Default = false,
		Callback = function(autoSaber)
			_G.AutoSaber = autoSaber
		end,
	})

	local quests = tbl.Quests
	local addToggle = quests.AddToggle
	local options = { Name = "Auto Warden Sword", Description = "", Default = false }
	local n3 = 528720079

	local function callback(wardenBoss)
		_G.WardenBoss = wardenBoss
		if n3 ~= 199765838 then
			return
		end
		n3 = 3788936127
	end

	local v5 = bit32.bxor(v3, 1271020473)
	n3 = bit32.bxor(528720079, v5)
	options.Callback = callback
	Q = addToggle(quests, options)

	Q = tbl.Quests:AddToggle({
		Name = "Auto Long Sword",
		Description = "",
		Default = false,
		Callback = function(longsWord)
			_G.LongsWord = longsWord
		end,
	})

	Q = tbl.Quests:AddToggle({
		Name = "Auto Canvendish Sword",
		Description = "",
		Default = false,
		Callback = function(autoCavender)
			_G.Auto_Cavender = autoCavender
		end,
	})

	Q = tbl.Quests:AddToggle({
		Name = "Auto Twin Hooks",
		Description = "",
		Default = false,
		Callback = function(twinHook)
			_G.TwinHook = twinHook
		end,
	})

	Q = tbl.Quests:AddToggle({
		Name = "Auto Bigmom",
		Description = "",
		Default = false,
		Callback = function(autoBigmom)
			_G.AutoBigmom = autoBigmom
		end,
	})

	Q = tbl.Quests:AddToggle({
		Name = "Auto Midnight Blade",
		Description = "",
		Default = false,
		Callback = function(autoEcBoss)
			_G.AutoEcBoss = autoEcBoss
		end,
	})

	Q = tbl.Quests:AddToggle({
		Name = "Auto Black Spikey",
		Description = "",
		Default = false,
		Callback = function(blackSpikey)
			_G.BlackSpikey = blackSpikey
		end,
	})

	Q = tbl.Quests:AddToggle({
		Name = "Auto Dragon Trident",
		Description = "",
		Default = false,
		Callback = function(autoTridentW2)
			_G.AutoTridentW2 = autoTridentW2
		end,
	})

	local quests2 = tbl.Quests
	local addToggle2 = quests2.AddToggle
	local options2 = { Name = "Auto Bisento V2", Description = "", Default = false }
	local v6 = bit32.bxor(v3, 1379655566)

	local function callback2(greybeard)
		_G.Greybeard = greybeard
		if v6 + 253708137 ~= 63791280 then
			return
		end
		v6 = bit32.bxor(v6, 516132469)
	end

	v6 = bit32.bxor(v6, (n2 + 3401192822) % 4294967296)
	options2.Callback = callback2
	Q = addToggle2(quests2, options2)

	Q = tbl.Quests:AddToggle({
		Name = "Auto Dark Blade V3",
		Description = "",
		Default = false,
		Callback = function(darkBladev3)
			_G.DarkBladev3 = darkBladev3
		end,
	})

	v4 = bit32.band(n2, 805008430)
end

tbl.Quests:AddSection("Accessories")

Q = tbl.Quests:AddToggle({
	Name = "Auto Usoap's Hat",
	Description = "",
	Default = false,
	Callback = function(autoGetUsoap)
		_G.AutoGetUsoap = autoGetUsoap
	end,
})

do
	local quests = tbl.Quests
	local addToggle = quests.AddToggle
	local options = { Name = "Auto Marine Coat", Description = "", Default = false }
	local v5 = bit32.bxor(v3, 1120071100)

	local function callback(marinesCoat)
		_G.MarinesCoat = marinesCoat
		if v5 ~= 324787966 then
			v5 = bit32.bxor(v5, 2144570655)
			return
		end
	end

	v5 = bit32.bxor(v5, (v4 + 4285739483) % 4294967296)
	options.Callback = callback
	Q = addToggle(quests, options)
end

Q = tbl.Quests:AddToggle({
	Name = "Auto Swan Coat",
	Description = "",
	Default = false,
	Callback = function(swanCoat)
		_G.SwanCoat = swanCoat
	end,
})

Q = tbl.Quests:AddToggle({
	Name = "Auto Swan Glasses",
	Description = "",
	Default = false,
	Callback = function(autoSwanGG)
		_G.Auto_SwanGG = autoSwanGG
	end,
})

Q = tbl.Quests:AddToggle({
	Name = "Auto Lei Accessory",
	Description = "",
	Default = false,
	Callback = function(autoKilo)
		_G.AutoKilo = autoKilo
	end,
})

tbl.Quests:AddSection("Gun")

Q = tbl.Quests:AddToggle({
	Name = "Auto Serpent Bow",
	Description = "",
	Default = false,
	Callback = function(autoSerpentBow)
		_G.AutoSerpentBow = autoSerpentBow
	end,
})

tbl.Quests:AddSection("Other")

Q = tbl.Quests:AddToggle({
	Name = "Auto Cybrog",
	Description = "",
	Default = false,
	Callback = function(autoColShad)
		_G.AutoColShad = autoColShad
	end,
})

Q = tbl.Quests:AddToggle({
	Name = "Auto Darkbeard",
	Description = "",
	Default = false,
	Callback = function(autoDefDarkCoat)
		_G.Auto_Def_DarkCoat = autoDefDarkCoat
	end,
})

Q = tbl.Quests:AddToggle({
	Name = "Auto Unlocked DonSwan",
	Description = "",
	Default = false,
	Callback = function(autoDonAcces)
		_G.Auto_DonAcces = autoDonAcces
	end,
})

Bartilo = tbl.Quests:AddToggle({
	Name = "Auto Done Bartilo Quest",
	Description = "",
	Default = false,
	Callback = function(bartiloQuest)
		_G.Bartilo_Quest = bartiloQuest
	end,
})

CitizenQ = tbl.Quests:AddToggle({
	Name = "Auto Done Citizen Quest",
	Description = "",
	Default = false,
	Callback = function(citizenQuest)
		_G.CitizenQuest = citizenQuest
	end,
})

Q = tbl.Quests:AddToggle({
	Name = "Auto Training Dummy",
	Description = "",
	Default = false,
	Callback = function(dummyMan)
		_G.DummyMan = dummyMan
	end,
})

tbl.Quests:AddSection("Haki Color")

tbl.Quests:AddButton({
	Name = "Buy Buso Colors",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("ColorsDealer", "2")
	end,
})

Q = tbl.Quests:AddToggle({
	Name = "Auto Rainbow Haki",
	Description = "",
	Default = false,
	Callback = function(autoRainbowHaki)
		_G.Auto_Rainbow_Haki = autoRainbowHaki
	end,
})

Q = tbl.Quests:AddToggle({
	Name = "Accept Rainbow Haki Quest",
	Description = "",
	Default = false,
	Callback = function(getQFast)
		_G.GetQFast = getQFast
	end,
})

Q = tbl.Quests:AddToggle({
	Name = "Auto Teleport Barista Cousin",
	Description = "",
	Default = false,
	Callback = function(tpMasterA)
		_G.Tp_MasterA = tpMasterA
	end,
})

tbl.Quests:AddSection("Observation")
local n2 = n + v4 - v4

Q = tbl.Quests:AddToggle({
	Name = "Auto Farm Observation",
	Description = "",
	Default = false,
	Callback = function(obsFarm)
		_G.obsFarm = obsFarm
	end,
})

Q = tbl.Quests:AddToggle({
	Name = "Auto Observation V2",
	Description = "",
	Default = false,
	Callback = function(autoKenVTWO)
		_G.AutoKenVTWO = autoKenVTWO
	end,
})

tbl.Quests:AddSection("Fighting Style")

do
	local quests = tbl.Quests
	local addToggle = quests.AddToggle
	local options = { Name = "Auto Superhuman", Description = "", Default = false }
	local n3 = 65578203

	local function callback(autoSuperHuman)
		_G.Auto_SuperHuman = autoSuperHuman
		if n3 + 134299191 ~= 35689852 then
			return
		end
		n3 = bit32.bxor(n3, 20941913)
	end

	local v5 = bit32.bxor(v, 397781273)
	n3 = bit32.bxor(65578203, v5)
	options.Callback = callback
	SuperHuman = addToggle(quests, options)
end

DeathStep = tbl.Quests:AddToggle({
	Name = "Auto DeathStep",
	Description = "",
	Default = false,
	Callback = function(autoDeathStep)
		_G.AutoDeathStep = autoDeathStep
	end,
})

local n3

do
	local v5 = bit32.bxor(v3, v)
	local v6 = table.pack(bit32.band(v2, 4294967295))
	local v7 = table.pack(bit32.band(v6[1], 65535))
	local v8 = bit32.band(3187 * v7[1] + bit32.lshift(bit32.band(3187 * bit32.rshift(v6[1], 16) + 62322 * v7[1], 65535), 16), 4294967295)
	local v9 = table.pack(bit32.band(bit32.bnot(v2), 4294967295))
	local v10 = table.pack(bit32.band(v9[1], 65535))
	n3 = (v5 + 4084337779 + (v8 + bit32.band(3187 * v10[1] + bit32.lshift(bit32.band(3187 * bit32.rshift(v9[1], 16) + 62322 * v10[1], 65535), 16), 4294967295))) % 4294967296
end

SharkManV2 = tbl.Quests:AddToggle({
	Name = "Auto Sharkman Karate",
	Description = "",
	Default = false,
	Callback = function(autoSharkManKarate)
		_G.Auto_SharkMan_Karate = autoSharkManKarate
	end,
})

do
	local quests = tbl.Quests
	local addToggle = quests.AddToggle
	local options = { Name = "Auto ElectricClaw", Description = "", Default = false }
	local v5 = bit32.bxor(n3, 1532821016)

	local function callback(autoElectricClaw)
		_G.Auto_Electric_Claw = autoElectricClaw
		if bit32.bxor(v5, 174046122) ~= 28365421 then
			return
		end
		v5 = bit32.bxor(v5, 2432653109)
	end

	v5 = bit32.bxor(v5, v4 + 58092965)
	options.Callback = callback
	ElectricClaw = addToggle(quests, options)
end

DragonTalon = tbl.Quests:AddToggle({
	Name = "Auto DragonTalon",
	Description = "",
	Default = false,
	Callback = function(autoDragonTalon)
		_G.AutoDragonTalon = autoDragonTalon
	end,
})

Godhuman = tbl.Quests:AddToggle({
	Name = "Auto Godhuman",
	Description = "",
	Default = false,
	Callback = function(autoGodHuman)
		_G.Auto_God_Human = autoGodHuman
	end,
})

SanguineArt = tbl.Quests:AddToggle({
	Name = "Auto SanguineArt",
	Description = "",
	Default = false,
	Callback = function(snaguine)
		_G.Snaguine = snaguine
	end,
})

tbl.SeaEvent:AddButton({
	Name = "Remove Lighting Effect",
	Callback = function()
		game:GetService("Lighting").BaseAtmosphere:Destroy()
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "Ship Speed Modifier",
	Default = false,
	Callback = function(speedBoat)
		getgenv().SpeedBoat = speedBoat
	end,
})

game:GetService("RunService").RenderStepped:Connect(function()
	if getgenv().SpeedBoat then
		local localPlayer = game:GetService("Players").LocalPlayer

		if localPlayer.Character and localPlayer.Character:FindFirstChild("Humanoid") and localPlayer.Character.Humanoid.Sit then
			local v5 = game
			local getService = v5.GetService

			for _, child in pairs(getService(v5, "Workspace").Boats:GetChildren()) do
				local vehicleSeat = child:FindFirstChildWhichIsA("VehicleSeat")

				if vehicleSeat then
					vehicleSeat.MaxSpeed = SetSpeedBoat
				end
			end
		end
	end
end)

tbl.SeaEvent:AddSlider({
	Name = "Ship Speed",
	Min = 0,
	Max = 1000,
	Increment = 1,
	Default = 300,
	Callback = function(arg)
		SetSpeedBoat = arg
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "Auto Press W",
	Default = false,
	Callback = function(autoPressW)
		getgenv().AutoPressW = autoPressW
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "No Clip Ship",
	Default = false,
	Callback = function(noClipShip)
		getgenv().NoClipShip = noClipShip
	end,
})

tbl.SeaEvent:AddSection("Sea Event")

Q = tbl.SeaEvent:AddDropdown({
	Name = "Select Boats",
	Options = ListSeaBoat,
	Callback = function(selectedBoat)
		_G.SelectedBoat = selectedBoat
	end,
})

tbl.SeaEvent:AddButton({
	Name = "Buy Boats",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BuyBoat", _G.SelectedBoat)
	end,
})

Q = tbl.SeaEvent:AddDropdown({
	Name = "Select Sea Level",
	Options = ListSeaZone,
	Callback = function(dangerSc)
		_G.DangerSc = dangerSc
	end,
})

Q = tbl.SeaEvent:AddToggle({
	Name = "Auto Sail Boat",
	Description = "",
	Default = false,
	Callback = function(sailBoats)
		_G.SailBoats = sailBoats
	end,
})

tbl.SeaEvent:AddSection("Sea Event Entity")

tbl.SeaEvent:AddToggle({
	Name = "Auto Shark",
	Description = "",
	Default = false,
	Callback = function(shark)
		_G.Shark = shark
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "Auto Piranha",
	Description = "",
	Default = false,
	Callback = function(piranha)
		_G.Piranha = piranha
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "Auto Terror Shark",
	Description = "",
	Default = false,
	Callback = function(terrorShark)
		_G.TerrorShark = terrorShark
	end,
})

do
	local seaEvent = tbl.SeaEvent
	local v5 = seaEvent
	local addToggle = seaEvent.AddToggle
	local options = { Name = "Auto Fish Crew Member", Description = "", Default = false }
	local n4 = (n2 + 3721629443) % 4294967296

	local function callback(mobCrew)
		_G.MobCrew = mobCrew
		if bit32.bxor(n4, 7848878) ~= 42973445 then
			return
		end
		n4 = bit32.bxor(n4, 650534759)
	end

	local v6 = bit32.bxor(v, 262474921)
	n4 = bit32.bxor(n4, v6)
	options.Callback = callback
	addToggle(v5, options)
end

tbl.SeaEvent:AddToggle({
	Name = "Auto Haunted Crew Member",
	Description = "",
	Default = false,
	Callback = function(hcm)
		_G.HCM = hcm
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "Auto Attack PirateGrandBrigade",
	Description = "",
	Default = false,
	Callback = function(pgb)
		_G.PGB = pgb
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "Auto Attack Fish Boat",
	Description = "",
	Default = false,
	Callback = function(fishBoat)
		_G.FishBoat = fishBoat
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "Auto Attack Sea Beast",
	Description = "",
	Default = false,
	Callback = function(seaBeast1)
		_G.SeaBeast1 = seaBeast1
	end,
})

tbl.SeaEvent:AddSection("Sea Event Crafting")

tbl.SeaEvent:AddButton({
	Name = "Craft SharkTooth",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "SharkTooth" }))
	end,
})

tbl.SeaEvent:AddButton({
	Name = "Craft TerrorJaw",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "TerrorJaw" }))
	end,
})

tbl.SeaEvent:AddButton({
	Name = "Craft SharkAnchor",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "SharkAnchor" }))
	end,
})

tbl.SeaEvent:AddButton({
	Name = "Craft LeviathanCrown",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "LeviathanCrown" }))
	end,
})

tbl.SeaEvent:AddButton({
	Name = "Craft LeviathanShield",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "LeviathanShield" }))
	end,
})

tbl.SeaEvent:AddButton({
	Name = "Craft LeviathanBoat",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "LeviathanBoat" }))
	end,
})

tbl.SeaEvent:AddButton({
	Name = "Craft LegendaryScroll",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "LegendaryScroll" }))
	end,
})

tbl.SeaEvent:AddButton({
	Name = "Craft MythicalScroll",
	Description = "",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "MythicalScroll" }))
	end,
})

tbl.SeaEvent:AddSection("Kitsune Event")
local v5

do
	local paragraph11 = tbl.SeaEvent:AddParagraph("Kitsune Island Status", "")
	local v6 = spawn

	local function fn()
		while wait(0.2) do
			if workspace.Map:FindFirstChild("KitsuneIsland") then
				paragraph11:SetDesc("Kitsune Island : True")
			elseif workspace._WorldOrigin.Locations:FindFirstChild("Kitsune Island") then
				paragraph11:SetDesc("Kitsune Island : True")
			else
				paragraph11:SetDesc("Kitsune Island : False")
			end
		end
	end

	v5 = bit32.band((v4 - 987179123) % 4294967296, v)
	v6(fn)
end

tbl.SeaEvent:AddToggle({
	Name = "Auto Find Kitsune Island",
	Description = "",
	Default = false,
	Callback = function(autofindKitIs)
		_G.AutofindKitIs = autofindKitIs
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "Auto Teleport to Shrine Actived",
	Description = "",
	Default = false,
	Callback = function(tweenShrine)
		_G.tweenShrine = tweenShrine
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "Auto Collect Azure Ember",
	Description = "",
	Default = false,
	Callback = function(collectEmber)
		_G.Collect_Ember = collectEmber
	end,
})

tbl.SeaEvent:AddToggle({
	Name = "Auto Trade Azure Ember",
	Description = "",
	Default = false,
	Callback = function(tradeEmber)
		_G.Trade_Ember = tradeEmber
	end,
})

tbl.SeaEvent:AddButton({
	Name = "Trade Azure Ember",
	Description = "",
	Callback = function()
		replicated.Modules.Net:FindFirstChild("RF/KitsuneStatuePray"):InvokeServer()
	end,
})

do
	local seaEvent = tbl.SeaEvent
	local v6 = seaEvent
	local addButton = seaEvent.AddButton
	local options = { Name = "Talk with kitsune statue", Description = "" }
	local n4 = 121807677

	local function callback()
		replicated.Modules.Net:FindFirstChild("RE/TouchKitsuneStatue"):FireServer()
		if bit32.bxor(n4, 51138513) ~= 66908536 then
			return
		end
		n4 = bit32.bxor(n4, 2554892327)
	end

	n4 = bit32.bxor(121807677, (n2 + 3898772899) % 4294967296)
	options.Callback = callback
	addButton(v6, options)
end

tbl.SeaEvent:AddSection("Frozen Dimension")
local v6, n4

do
	local paragraph11 = tbl.SeaEvent:AddParagraph("FrozenDimension Status", "")
	local v7 = spawn

	local function fn()
		pcall(function()
			while wait(0.2) do
				if workspace._WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
					paragraph11:SetDesc("Frozen Dimension : True")
				else
					paragraph11:SetDesc("Frozen Dimension : False")
				end
			end
		end)
	end

	local v8 = bit32.bxor(n3, 1293539223)
	v7(fn)
	local paragraph12 = tbl.SeaEvent:AddParagraph("Spy Status", "")

	spawn(function()
		while wait(0.2) do
			pcall(function()
				local v9 = string.match(replicated.Remotes.CommF_:InvokeServer("InfoLeviathan", "1"), "%d+")

				if v9 then
					paragraph12:SetDesc("Spy Leviathan : " .. tostring(v9))

					if tonumber(v9) == 5 then
						paragraph12:SetDesc("Spy Leviathan : Already Done!!")
					end
				end
			end)
		end
	end)

	local seaEvent = tbl.SeaEvent
	local v9 = seaEvent
	local addButton = seaEvent.AddButton
	local options = { Name = "Buy Spy" }
	local n5 = 57506558

	local function callback()
		local ReplicatedStorage = game:GetService("ReplicatedStorage")

		if n5 ~= 361725125 then
			n5 = bit32.bxor(n5, 3956439671)
		end

		ReplicatedStorage.Remotes.CommF_:InvokeServer("InfoLeviathan", "2")
	end

	local v10 = bit32.bxor(v, 508438538)
	n5 = bit32.bxor(57506558, v10)
	options.Callback = callback
	addButton(v9, options)

	tbl.SeaEvent:AddToggle({
		Name = "Auto Teleport Frozen Dimension",
		Description = "",
		Default = false,
		Callback = function(frozenTP)
			_G.FrozenTP = frozenTP
		end,
	})

	tbl.SeaEvent:AddToggle({
		Name = "Auto Drive To Hydra Island",
		Description = "",
		Default = false,
		Callback = function(sailBoatHydra)
			_G.SailBoat_Hydra = sailBoatHydra
		end,
	})

	tbl.SeaEvent:AddToggle({
		Name = "Auto Attack Leviathan",
		Description = "",
		Default = false,
		Callback = function(leviathan1)
			_G.Leviathan1 = leviathan1
		end,
	})

	local flag = false

	local function fn2(key, arg)
		if Core then
			local christmas = Core.Christmas

			if christmas then
				if christmas.Enabled[key] == true ~= arg then
					christmas:SetEnabled(key, arg)
					return
				end
				return
			end
		end

		if arg and not flag then
			flag = true

			window:Notify({
				Title = "Christmas Event",
				Content = "This core has no Christmas features yet, update the core first",
				Image = "rbxassetid://132684424743910",
				Duration = 5,
			})
		end
	end

	local function fn3(key, arg)
		if Core then
			local christmas = Core.Christmas

			if christmas then
				christmas.Options[key] = arg
			end
		end
	end

	tbl.Christmas:AddSection("Status")
	local paragraph13 = tbl.Christmas:AddParagraph("Christmas Event", "Loading...")

	task.spawn(function()
		while task.wait(1) do
			pcall(function()
				local christmas = Core and Core.Christmas
				local v11 = paragraph13
				local setDesc = paragraph13.SetDesc
				local str3

				if christmas then
					str3 = christmas:Info() or "Not available in this core"
				else
					str3 = "Not available in this core"
					setDesc(v11, str3)
					return
				end

				setDesc(v11, str3)
			end)
		end
	end)

	tbl.Christmas:AddSection("Candy")
	v6 = bit32.bxor(v8, v5)

	tbl.Christmas:AddToggle({
		Name = "Auto Candy",
		Description = "Breaks gift boxes and beats the thieves for Stockings and Ornaments",
		Default = false,
		Callback = function(arg)
			fn2("GiftBox", arg)
		end,
	})

	tbl.Christmas:AddToggle({
		Name = "Ignore Thieves",
		Description = "Only breaks the boxes",
		Default = false,
		Callback = function(arg)
			fn3("IgnoreMobs", arg)
		end,
	})

	tbl.Christmas:AddSection("Christmas Present")

	tbl.Christmas:AddToggle({
		Name = "Auto Christmas Present",
		Description = "Picks up your gift from the giant present every hour",
		Default = false,
		Callback = function(arg)
			fn2("Present", arg)
		end,
	})

	tbl.Christmas:AddDropdown({
		Name = "After Collecting",
		Description = "What to do with the gift",
		Options = { "Store", "Open", "Keep" },
		Default = "Store",
		Callback = function(arg)
			fn3("AfterPresent", arg)
		end,
	})

	tbl.Christmas:AddSection("Santa Deliveries")

	tbl.Christmas:AddToggle({
		Name = "Auto Delivery",
		Description = "Delivers Santa's presents into the chimneys for Candy, 8 every 30 minutes",
		Default = false,
		Callback = function(arg)
			fn2("Deliver", arg)
		end,
	})

	tbl.Christmas:AddToggle({
		Name = "Auto Restock Delivery",
		Description = "Uses 10 Stockings for 8 more deliveries",
		Default = false,
		Callback = function(arg)
			fn3("Restock", arg)
		end,
	})

	tbl.Christmas:AddSection("Krampus Boss")

	tbl.Christmas:AddToggle({
		Name = "Auto Krampus",
		Description = "Enters the open portal, fights Krampus, takes the loot and leaves",
		Default = false,
		Callback = function(arg)
			fn2("Krampus", arg)
		end,
	})

	n4 = v + v6

	tbl.Christmas:AddToggle({
		Name = "Dodge Krampus Attacks",
		Description = "",
		Default = true,
		Callback = function(arg)
			fn3("Dodge", arg)
		end,
	})

	tbl.Christmas:AddToggle({
		Name = "Auto Summon Krampus",
		Description = "Uses 10 Stockings and 30 Ornaments each time",
		Default = false,
		Callback = function(arg)
			fn2("Summon", arg)
		end,
	})

	tbl.Christmas:AddSection("Candy Shop")
	local paragraph14 = tbl.Christmas:AddParagraph("Candy Shop", "Loading...")
	local christmas = tbl.Christmas
	local v11 = christmas
	local addDropdown = christmas.AddDropdown

	local options2 = {
		Name = "Things To Buy",
		Description = "Stats Refund and Race Reroll are only bought with Buy Once",
		Options = Core.Christmas:ShopList(),
		Default = {},
		MultiSelect = true,
	}

	local n6 = 76077985

	local function callback2(arg)
		fn3("ShopItems", arg)
		if bit32.bxor(n6, 432447159) ~= 186228503 then
			return
		end
		n6 = bit32.bxor(n6, 3857257703)
	end

	n6 = bit32.bxor(76077985, (v5 - 3932263333) % 4294967296)
	options2.Callback = callback2
	addDropdown(v11, options2)

	tbl.Christmas:AddToggle({
		Name = "Auto Candy Shop",
		Description = "Keeps buying the picked things with your Candy",
		Default = false,
		Callback = function(arg)
			fn2("Shop", arg)
		end,
	})

	tbl.Christmas:AddButton({
		Name = "Buy Once",
		Description = "Buys every picked thing one time",
		Callback = function()
			if Core then
				local christmas2 = Core.Christmas

				if christmas2 and christmas2.BuyOnce then
					if christmas2:BuyOnce() ~= 0 then
						return
					end

					window:Notify({
						Title = "Candy Shop",
						Content = "Pick something in Things To Buy first",
						Image = "rbxassetid://132684424743910",
						Duration = 5,
					})
				end
			end
		end,
	})

	tbl.Christmas:AddSlider({
		Name = "Keep Candy For Later",
		Min = 0,
		Max = 5000,
		Increment = 50,
		Default = 0,
		Callback = function(arg)
			fn3("ShopKeep", arg)
		end,
	})

	tbl.Christmas:AddSlider({
		Name = "Times Per Thing (0 = no limit)",
		Min = 0,
		Max = 100,
		Increment = 1,
		Default = 0,
		Callback = function(arg)
			fn3("ShopTimes", arg)
		end,
	})

	tbl.Christmas:AddToggle({
		Name = "2x EXP Only When It Ran Out",
		Description = "",
		Default = true,
		Callback = function(arg)
			fn3("ShopEXPEmpty", arg)
		end,
	})

	tbl.Christmas:AddSection("Winter Gacha")
	local paragraph15 = tbl.Christmas:AddParagraph("Winter Gacha", "Loading...")

	tbl.Christmas:AddToggle({
		Name = "Auto Winter Gacha",
		Description = "Flies to the gacha NPC and rolls, 250 Candy per roll",
		Default = false,
		Callback = function(arg)
			fn2("Gacha", arg)
		end,
	})

	tbl.Christmas:AddSlider({
		Name = "Gacha Keep Candy",
		Min = 0,
		Max = 5000,
		Increment = 50,
		Default = 0,
		Callback = function(arg)
			fn3("GachaKeep", arg)
		end,
	})

	task.spawn(function()
		while task.wait(1) do
			pcall(function()
				local christmas2 = Core and Core.Christmas
				local v12 = paragraph14
				local setDesc = paragraph14.SetDesc
				local str3

				if christmas2 then
					str3 = christmas2:ShopInfo() or "Not available in this core"
				else
					str3 = "Not available in this core"
				end

				setDesc(v12, str3)
				local v13 = paragraph15
				local setDesc2 = paragraph15.SetDesc
				local str4

				if christmas2 then
					str4 = christmas2:GachaInfo() or "Not available in this core"
				else
					str4 = "Not available in this core"
					setDesc2(v13, str4)
					return
				end

				setDesc2(v13, str4)
			end)
		end
	end)
end

tbl.Prehistoric:AddSection("Dojo")

tbl.Prehistoric:AddButton({
	Title = "Teleport To Dragon Dojo",
	Callback = function()
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(5661.532, 1013.09076, -334.965))
		_tp(CFrame.new(5814.42724609375, 1208.3267822265625, 884.57855224609375))
	end,
})

DojoQ = tbl.Prehistoric:AddToggle({
	Name = "Auto Dojo Trainer",
	Description = "",
	Default = false,
	Callback = function(dojoo)
		_G.Dojoo = dojoo
	end,
})

BlazeEM = tbl.Prehistoric:AddToggle({
	Name = "Auto Dragon Hunter",
	Description = "",
	Default = false,
	Callback = function(farmBlazeEM)
		_G.FarmBlazeEM = farmBlazeEM
	end,
})

tbl.Prehistoric:AddSection("Droco Trial")

Toggle = tbl.Prehistoric:AddToggle({
	Name = "Tween To Upgrade Droco Trial",
	Description = "",
	Default = false,
	Callback = function(upgDrago)
		_G.UPGDrago = upgDrago
	end,
})

do
	local prehistoric = tbl.Prehistoric
	local addToggle = prehistoric.AddToggle
	local options = { Name = "Auto Draco V1", Description = "", Default = false }
	local n5 = 198891353

	local function callback(dragoV1)
		_G.DragoV1 = dragoV1
		if n5 ~= 379678463 then
			n5 = bit32.bxor(n5, 4025153989)
			return
		end
	end

	n5 = bit32.bxor(198891353, v5 + 492023669)
	options.Callback = callback
	Toggle = addToggle(prehistoric, options)
end

fireflower = tbl.Prehistoric:AddToggle({
	Name = "Auto Draco V2",
	Description = "",
	Default = false,
	Callback = function(autoFireFlowers)
		_G.AutoFireFlowers = autoFireFlowers
	end,
})

Toggle = tbl.Prehistoric:AddToggle({
	Name = "Auto Draco V3",
	Description = "",
	Default = false,
	Callback = function(dragoV3)
		_G.DragoV3 = dragoV3
	end,
})

Toggle = tbl.Prehistoric:AddToggle({
	Name = "Auto Relic Draco Trial",
	Description = "",
	Default = false,
	Callback = function(relic123)
		_G.Relic123 = relic123
	end,
})

Toggle = tbl.Prehistoric:AddToggle({
	Name = "Auto Train Droco v4",
	Description = "",
	Default = false,
	Callback = function(trainDrago)
		_G.TrainDrago = trainDrago
	end,
})

dragoTpVolcano = tbl.Prehistoric:AddToggle({
	Name = "Tween to Droco Trials",
	Description = "",
	Default = false,
	Callback = function(tpDragoPrehis)
		_G.TpDrago_Prehis = tpDragoPrehis
	end,
})

bdrago = tbl.Prehistoric:AddToggle({
	Name = "Swap Drago Race",
	Description = "",
	Default = false,
	Callback = function(buyDrago)
		_G.BuyDrago = buyDrago
	end,
})

local v7, n5

do
	local n6 = v5 // v6

	UpTalon = tbl.Prehistoric:AddToggle({
		Name = "Upgrade Dragon Talon With Uzoth",
		Description = "",
		Default = false,
		Callback = function(dtUzoth)
			_G.DT_Uzoth = dtUzoth
		end,
	})

	tbl.Prehistoric:AddSection("Volcano Crafting")
	local prehistoric = tbl.Prehistoric
	local v8 = prehistoric
	local addButton = prehistoric.AddButton
	local options = { Name = "Craft Dragonheart", Description = "" }
	local n7 = 46506677

	local function callback()
		local tbl2 = {}

		if n7 + 70701154 ~= 128498788 then
			n7 = bit32.bxor(n7, 1244099927)
		end

		tbl2[1] = "CraftItem"
		tbl2[2] = "Craft"
		tbl2[3] = "Dragonheart"
		game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack(tbl2))
	end

	local v9 = bit32.bxor(v6, 456456289)
	n7 = bit32.bxor(46506677, v9)
	options.Callback = callback
	addButton(v8, options)

	tbl.Prehistoric:AddButton({
		Name = "Craft Dragonstorm",
		Description = "",
		Callback = function()
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "Dragonstorm" }))
		end,
	})

	tbl.Prehistoric:AddButton({
		Name = "Craft Dino Hood",
		Callback = function()
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "DinoHood" }))
		end,
	})

	tbl.Prehistoric:AddButton({
		Name = "Craft T-Rex Skull",
		Callback = function()
			game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer(unpack({ "CraftItem", "Craft", "TRexSkull" }))
		end,
	})

	tbl.Prehistoric:AddSection("Prehistoric Island")
	local paragraph11 = tbl.Prehistoric:AddParagraph("Prehistoric Island Status", "")

	spawn(function()
		while wait(0.2) do
			if workspace.Map:FindFirstChild("PrehistoricIsland") then
				paragraph11:SetDesc("Prehistoric Island : True")
			elseif workspace._WorldOrigin.Locations:FindFirstChild("Prehistoric Island") then
				paragraph11:SetDesc("Prehistoric Island : True")
			else
				paragraph11:SetDesc("Prehistoric Island : False")
			end
		end
	end)

	tbl.Prehistoric:AddButton({
		Name = "Craft Volcanic Magnet",
		Callback = function()
			game:GetService("ReplicatedStorage").Modules.Net["RF/Craft"]:InvokeServer("PossibleHardcode", "Volcanic Magnet")
		end,
	})

	tbl.Prehistoric:AddToggle({
		Name = "Craft Volcanic Magnet",
		Default = false,
		Callback = function(autoCraftVolcanic)
			getgenv().AutoCraftVolcanic = autoCraftVolcanic
		end,
	})

	tbl.Prehistoric:AddToggle({
		Name = "Auto Find Prehistoric Island",
		Description = "",
		Default = false,
		Callback = function(prehisFind)
			_G.Prehis_Find = prehisFind
			PrehisUser.Find = prehisFind
		end,
	})

	tbl.Prehistoric:AddToggle({
		Name = "Auto Start Volcano Event",
		Default = false,
		Callback = function(autoStartPrehistoric)
			_G.AutoStartPrehistoric = autoStartPrehistoric
		end,
	})

	tbl.Prehistoric:AddToggle({
		Name = "Auto Patch Volcano Event",
		Description = "",
		Default = false,
		Callback = function(prehisSkills)
			_G.Prehis_Skills = prehisSkills
			PrehisUser.Skills = prehisSkills
		end,
	})

	local prehistoric2 = tbl.Prehistoric
	v7 = bit32.bxor(v6, 525546018)

	Kaura = prehistoric2:AddToggle({
		Name = "Kill Aura",
		Description = "",
		Default = false,
		Callback = function(killAuraFull)
			_G.KillAuraFull = killAuraFull
		end,
	})

	Vocan = tbl.Prehistoric:AddToggle({
		Name = "Auto Collect Dino Bones",
		Description = "",
		Default = false,
		Callback = function(prehisDb)
			_G.Prehis_DB = prehisDb
		end,
	})

	Vocan = tbl.Prehistoric:AddToggle({
		Name = "Auto Collect Dragon Eggs",
		Description = "",
		Default = false,
		Callback = function(prehisDe)
			_G.Prehis_DE = prehisDe
			PrehisUser.DE = prehisDe
		end,
	})

	local prehistoric3 = tbl.Prehistoric
	local addToggle = prehistoric3.AddToggle
	local options2 = { Name = "Auto Reset When Complete Volcano", Description = "", Default = false }
	local n8 = bit32.bxor(v7, 260012091)

	local function callback2(resetPH)
		_G.ResetPH = resetPH
		if n8 ~= 310447874 then
			return
		end
		n8 = 2197565199
	end

	n8 = bit32.bxor(n8, (n6 - 3880183917) % 4294967296)
	options2.Callback = callback2
	n5 = n6 + v7
	Toggle = addToggle(prehistoric3, options2)
end

tbl.Race:AddSection("Mirage Island")

do
	local paragraph11 = tbl.Race:AddParagraph("FullMoon Status", "")
	local paragraph12 = tbl.Race:AddParagraph("Mirage Island Status", "")

	spawn(function()
		while wait(0.2) do
			if workspace.Map:FindFirstChild("MysticIsland") then
				paragraph12:SetDesc("Mirage Island : True")
			elseif workspace._WorldOrigin.Locations:FindFirstChild("Mirage Island") then
				paragraph12:SetDesc("Mirage Island : True")
			else
				paragraph12:SetDesc("Mirage Island : False")
			end
		end
	end)

	spawn(function()
		while wait(0.2) do
			pcall(function()
				local v8 = Getmoon()

				if v8 ~= "http://www.roblox.com/asset/?id=9709135895" then
					if v8 ~= "http://www.roblox.com/asset/?id=9709139597" then
						if v8 ~= "http://www.roblox.com/asset/?id=9709143733" then
							if v8 ~= "http://www.roblox.com/asset/?id=9709149052" then
								if v8 ~= "http://www.roblox.com/asset/?id=9709149431" then
									if v8 ~= "http://www.roblox.com/asset/?id=9709149680" then
										if v8 ~= "http://www.roblox.com/asset/?id=9709150086" then
											if v8 ~= "http://www.roblox.com/asset/?id=9709150401" then
												return
											end
											paragraph11:SetDesc("Moon : 7 / 8")
											return
										end

										paragraph11:SetDesc("Moon : 6 / 8")
										return
									end

									paragraph11:SetDesc("Moon : 5 / 8 [ Last Night ]")
									return
								end

								paragraph11:SetDesc("Moon : 4 / 8 [ Full Moon ]")
								return
							end

							paragraph11:SetDesc("Moon : 3 / 8 [ Next Night ]")
							return
						end

						paragraph11:SetDesc("Moon : 2 / 8")
						return
					end

					paragraph11:SetDesc("Moon : 1 / 8")
					return
				end

				paragraph11:SetDesc("Moon : 0 / 8")
			end)
		end
	end)
end

tbl.Race:AddToggle({
	Name = "Auto Find Mirage Island",
	Description = "",
	Default = false,
	Callback = function(findMirage)
		_G.FindMirage = findMirage
	end,
})

tbl.Race:AddToggle({
	Name = "Esp Mirage Island",
	Description = "",
	Value = false,
	Callback = function(arg)
		MirageIslandESP = arg

		if MirageIslandESP then
			task.spawn(function()
				while MirageIslandESP do
					if UpdateIslandMirageESP then
						UpdateIslandMirageESP()
					end

					task.wait(1)
				end
			end)

			return
		end

		if UpdateIslandMirageESP then
			UpdateIslandMirageESP()
		end
	end,
})

tbl.Race:AddToggle({
	Name = "Auto Tween To Mirage Island",
	Description = "",
	Default = false,
	Callback = function(autoMysticIsland)
		_G.AutoMysticIsland = autoMysticIsland
	end,
})

tbl.Race:AddToggle({
	Name = "Auto Tween To Highest Point",
	Description = "",
	Default = false,
	Callback = function(highestMirage)
		_G.HighestMirage = highestMirage
	end,
})

local n6

do
	local race = tbl.Race
	local v8 = table.pack(bit32.band(n4, 4294967295))
	local v9 = table.pack(bit32.band(n5, 4294967295))
	local v10 = table.pack(bit32.band(v8[1], 65535))
	local v11 = table.pack(bit32.rshift(v8[1], 16))
	local v12 = table.pack(bit32.band(v9[1], 65535))
	local v13 = bit32.band(v10[1] * v12[1] + bit32.lshift(bit32.band(v10[1] * bit32.rshift(v9[1], 16) + v11[1] * v12[1], 65535), 16), 4294967295)

	race:AddToggle({
		Name = "Auto Collect Gear",
		Description = "",
		Default = false,
		Callback = function(tpgear)
			_G.TPGEAR = tpgear
		end,
	})

	tbl.Race:AddToggle({
		Name = "Change Transparency can see",
		Description = "",
		Default = false,
		Callback = function(can)
			_G.can = can
		end,
	})

	tbl.Race:AddToggle({
		Name = "Auto Tween Advanced Fruit Dealer",
		Description = "",
		Default = false,
		Callback = function(addealer)
			_G.Addealer = addealer
		end,
	})

	tbl.Race:AddToggle({
		Name = "Auto Collect Mirage Chest",
		Description = "",
		Default = false,
		Callback = function(farmChestM)
			_G.FarmChestM = farmChestM
		end,
	})

	tbl.Race:AddToggle({
		Name = "Auto Look At Moon",
		Description = "",
		Default = false,
		Callback = function(arg)
			LookM = arg
		end,
	})

	tbl.Race:AddToggle({
		Name = "Look Moon + Auto V3",
		Description = "",
		Default = false,
		Callback = function(arg)
			LookMV3 = arg
		end,
	})

	tbl.Race:AddButton({
		Name = "Talk With Stone",
		Description = "",
		Callback = function()
			replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Begin")
			replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Check")
			replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Teleport")
			replicated:WaitForChild("Remotes"):WaitForChild("CommF_"):InvokeServer("RaceV4Progress", "Continue")
		end,
	})

	tbl.Race:AddSection("Races V2 And V3")

	RaceMink = tbl.Race:AddToggle({
		Name = "Auto Upgrade Mink",
		Description = "",
		Default = false,
		Callback = function(autoMink)
			_G.Auto_Mink = autoMink
		end,
	})

	RaceHuman = tbl.Race:AddToggle({
		Name = "Auto Upgrade Human",
		Description = "",
		Default = false,
		Callback = function(autoHuman)
			_G.Auto_Human = autoHuman
		end,
	})

	RaceSky = tbl.Race:AddToggle({
		Name = "Auto Upgrade Angel",
		Description = "",
		Default = false,
		Callback = function(autoSkypiea)
			_G.Auto_Skypiea = autoSkypiea
		end,
	})

	RaceFish = tbl.Race:AddToggle({
		Name = "Auto Upgrade FishMan",
		Description = "",
		Default = false,
		Callback = function(autoFish)
			_G.Auto_Fish = autoFish
		end,
	})

	tbl.Race:AddSection("Trial Race V4")
	local paragraph11 = tbl.Race:AddParagraph("Tiers V4 Status", "")

	spawn(function()
		pcall(function()
			while wait(0.2) do
				paragraph11:SetDesc("Tiers - V4 : " .. " " .. plr.Data.Race.C.Value)
			end
		end)
	end)

	PullLv = tbl.Race:AddToggle({
		Name = "Auto Pull Lever",
		Description = "",
		Default = false,
		Callback = function(lver)
			_G.Lver = lver
		end,
	})

	Train = tbl.Race:AddToggle({
		Name = "Auto Train V4",
		Description = "",
		Default = false,
		Callback = function(acientOne)
			_G.AcientOne = acientOne
		end,
	})

	tbl.Race:AddButton({
		Name = "Teleport to Temple of Time",
		Description = "",
		Callback = function()
			local localPlayer = game:GetService("Players").LocalPlayer

			if localPlayer.Character then
				local humanoidRootPart = localPlayer.Character:FindFirstChild("HumanoidRootPart")

				if humanoidRootPart then
					humanoidRootPart.CFrame = CFrame.new(28286.35546875, 14895.3017578125, 102.62469482421875)
				end
			end

			if not game:GetService("Workspace").Map:FindFirstChild("Temple of Time") and World3 then
				local mapStash = game:GetService("ReplicatedStorage"):FindFirstChild("MapStash")

				if mapStash and mapStash:FindFirstChild("Temple of Time") then
					mapStash["Temple of Time"].Parent = workspace.Map
				end
			end
		end,
	})

	tbl.Race:AddButton({
		Name = "Teleport to Ancient One",
		Description = "",
		Callback = function()
			local localPlayer = game:GetService("Players").LocalPlayer

			if localPlayer.Character then
				local humanoidRootPart = localPlayer.Character:FindFirstChild("HumanoidRootPart")

				if humanoidRootPart then
					humanoidRootPart.CFrame = CFrame.new(28286.35546875, 14895.3017578125, 102.62469482421875)
				end
			end

			if not game:GetService("Workspace").Map:FindFirstChild("Temple of Time") and World3 then
				local mapStash = game:GetService("ReplicatedStorage"):FindFirstChild("MapStash")

				if mapStash and mapStash:FindFirstChild("Temple of Time") then
					mapStash["Temple of Time"].Parent = workspace.Map
				end
			end

			task.wait(2)
			tween(CFrame.new(28981.552734375, 14888.4267578125, -120.245849609375))
		end,
	})

	tbl.Race:AddButton({
		Name = "Teleport to Ancient Clock",
		Description = "",
		Callback = function()
			local localPlayer = game:GetService("Players").LocalPlayer
			local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			local cframe = CFrame.new(28286.35546875, 14895.3017578125, 102.62469482421875)
			local cframe2 = CFrame.new(29549, 15069, -88)

			if humanoidRootPart then
				humanoidRootPart.CFrame = cframe
			end

			task.delay(2, function()
				_tp(cframe2)
			end)

			if not workspace.Map:FindFirstChild("Temple of Time") and World3 then
				local mapStash = game:GetService("ReplicatedStorage"):FindFirstChild("MapStash")

				if mapStash and mapStash:FindFirstChild("Temple of Time") then
					mapStash["Temple of Time"].Parent = workspace.Map
				end
			end
		end,
	})

	Doors = tbl.Race:AddToggle({
		Name = "Auto Teleport to Race Doors",
		Description = "",
		Default = false,
		Callback = function(tpDoor)
			_G.TPDoor = tpDoor
		end,
	})

	n6 = v13 // 2
end

Trials = tbl.Race:AddToggle({
	Name = "Auto Complete Trial Race",
	Description = "",
	Default = false,
	Callback = function(completeTrials)
		_G.Complete_Trials = completeTrials
	end,
})

AutoKill = tbl.Race:AddToggle({
	Name = "Auto Kill Player After Trial",
	Description = "",
	Default = false,
	Callback = function(defeating)
		_G.Defeating = defeating
	end,
})

tbl.Esp:AddSection("Stats")

StatusSelect = tbl.Esp:AddSlider({
	Name = "Stats Value",
	Description = "",
	Default = 10,
	Min = 0,
	Max = 1000,
	Rounding = 1,
	Callback = function(arg)
		pSats = arg
	end,
})

StatsUpg = tbl.Esp:AddToggle({
	Name = "Auto Melee",
	Description = "",
	Default = false,
	Callback = function(autoMelee)
		_G.Auto_Melee = autoMelee
	end,
})

StatsUpg = tbl.Esp:AddToggle({
	Name = "Auto Swords",
	Description = "",
	Default = false,
	Callback = function(autoSword)
		_G.Auto_Sword = autoSword
	end,
})

StatsUpg = tbl.Esp:AddToggle({
	Name = "Auto Gun",
	Description = "",
	Default = false,
	Callback = function(autoGun)
		_G.Auto_Gun = autoGun
	end,
})

StatsUpg = tbl.Esp:AddToggle({
	Name = "Auto Blox Fruit",
	Description = "",
	Default = false,
	Callback = function(autoDevilFruit)
		_G.Auto_DevilFruit = autoDevilFruit
	end,
})

StatsUpg = tbl.Esp:AddToggle({
	Name = "Auto Defense",
	Description = "",
	Default = false,
	Callback = function(autoDefense)
		_G.Auto_Defense = autoDefense
	end,
})

tbl.Esp:AddSection("Esp")
local v8
local esp = tbl.Esp
local v9 = table.pack(bit32.band(n5, 4294967295))
local v10 = table.pack(bit32.band(v9[1], 65535))
v8 = bit32.band(v10[1] * 33028 + bit32.lshift(bit32.band(v10[1] * 0 + bit32.rshift(v9[1], 16) * 33028, 65535), 16), 4294967295)

esp:AddToggle({
	Name = "Esp Berry",
	Description = "",
	Default = false,
	Callback = function(arg)
		BerryEsp = arg

		if arg then
			task.spawn(function()
				while BerryEsp do
					berriesEsp()
					task.wait()
				end
			end)

			return
		end

		for _, child in ipairs(workspace:GetChildren()) do
			if child:IsA("Part") and child.Name:match("BerryEspPart_.*") then
				child:Destroy()
			end
		end
	end,
})

tbl.Esp:AddToggle({
	Name = "Esp Player",
	Description = "",
	Default = false,
	Callback = function(arg)
		PlayerEsp = arg

		if arg then
			task.spawn(function()
				while PlayerEsp do
					EspPly()
					task.wait()
				end
			end)

			return
		end

		for _, player in next, game.Players:GetChildren() do
			pcall(function()
				if isnil(player.Character) or isnil(player.Character.Head) then
					return
				end

				if player.Character.Head:FindFirstChild("NameEsp" .. Number) then
					player.Character.Head:FindFirstChild("NameEsp" .. Number):Destroy()
				end
			end)
		end
	end,
})

tbl.Esp:AddToggle({
	Name = "Esp Chest",
	Description = "",
	Default = false,
	Callback = function(arg)
		ChestESP = arg

		if arg then
			task.spawn(function()
				while ChestESP do
					ChestEsp()
					task.wait()
				end
			end)

			return
		end

		local v11 = game
		local getService = v11.GetService

		for _, item in ipairs(getService(v11, "CollectionService"):GetTagged("_ChestTagged")) do
			local chestEspAttachment = item:FindFirstChild("ChestEspAttachment")

			if chestEspAttachment then
				chestEspAttachment:Destroy()
			end
		end
	end,
})

tbl.Esp:AddToggle({
	Name = "Esp Fruit",
	Description = "",
	Default = false,
	Callback = function(arg)
		DevilFruitESP = arg

		if arg then
			task.spawn(function()
				while DevilFruitESP do
					DevEsp()
					task.wait()
				end
			end)

			return
		end

		for _, value in next, workspace:GetChildren() do
			pcall(function()
				if value:FindFirstChild("Handle") and value.Handle:FindFirstChild("NameEsp" .. Number) then
					value.Handle:FindFirstChild("NameEsp" .. Number):Destroy()
				end
			end)
		end
	end,
})

tbl.Esp:AddToggle({
	Name = "Esp Island",
	Description = "",
	Default = false,
	Callback = function(arg)
		IslandESP = arg

		if arg then
			task.spawn(function()
				while IslandESP do
					LocationEsp()
					task.wait()
				end
			end)

			return
		end

		for _, value in next, workspace._WorldOrigin.Locations:GetChildren() do
			pcall(function()
				if value:FindFirstChild("NameEsp") then
					value:FindFirstChild("NameEsp"):Destroy()
				end
			end)
		end
	end,
})

do
	local esp2 = tbl.Esp
	local v11 = esp2
	local addToggle = esp2.AddToggle
	local options = { Name = "Esp Flower", Description = "", Default = false }
	local v12 = bit32.bxor(v, 325203826)

	local function callback(arg)
		FlowerESP = arg

		if v12 + 434331741 == 325209098 then
			v12 = bit32.bxor(v12, 2433332553)
		end

		if arg then
			task.spawn(function()
				while FlowerESP do
					flowerEsp()
					task.wait()
				end
			end)

			return
		end

		for _, child in pairs(workspace:GetChildren()) do
			pcall(function()
				if child.Name ~= "Flower2" then
					if child.Name == "Flower1" and child:FindFirstChild("NameEsp" .. Number) then
						child:FindFirstChild("NameEsp" .. Number):Destroy()
					end
				elseif child:FindFirstChild("NameEsp" .. Number) then
					child:FindFirstChild("NameEsp" .. Number):Destroy()
				end
			end)
		end
	end

	local v13 = bit32.bxor(n6, 1476251435)
	v12 = bit32.bxor(v12, v13)
	options.Callback = callback
	addToggle(v11, options)
end

tbl.Esp:AddToggle({
	Name = "Esp Legendary Sword",
	Description = "",
	Default = false,
	Callback = function(arg)
		LegenS = arg

		if arg then
			task.spawn(function()
				while LegenS do
					LegenSword()
					task.wait()
				end
			end)

			return
		end

		if workspace:FindFirstChild("Lgd") then
			workspace:FindFirstChild("Lgd"):Destroy()
		end
	end,
})

tbl.Esp:AddToggle({
	Name = "Esp Haki Color",
	Description = "",
	Default = false,
	Callback = function(arg)
		ColorEsp = arg

		if arg then
			task.spawn(function()
				while ColorEsp do
					HakiClorEsp()
					task.wait()
				end
			end)

			return
		end

		if workspace:FindFirstChild("Gay") then
			workspace:FindFirstChild("Gay"):Destroy()
		end
	end,
})

tbl.Esp:AddToggle({
	Name = "Esp Gear",
	Description = "",
	Default = false,
	Callback = function(arg)
		ESPGear = arg

		if arg then
			task.spawn(function()
				while ESPGear do
					gearEsp()
					task.wait()
				end
			end)

			return
		end

		local mysticIsland = workspace.Map:FindFirstChild("MysticIsland")
		local v11 = pairs
		local descendants

		if mysticIsland then
			descendants = mysticIsland:GetDescendants() or {}
		else
			descendants = {}
		end

		for _, descendant in v11(descendants) do
			pcall(function()
				if descendant:FindFirstChild("NameEsp") then
					descendant:FindFirstChild("NameEsp"):Destroy()
				end
			end)
		end
	end,
})

do
	local esp2 = tbl.Esp
	local v11 = esp2
	local addToggle = esp2.AddToggle
	local options = { Name = "Esp Sea Event Island", Description = "", Default = false }
	local n7 = 269873157

	local function callback(arg)
		EspEventIsland = arg

		if n7 == 252038388 then
			n7 = 3450786721
		end

		if arg then
			task.spawn(function()
				while EspEventIsland do
					EventIslandEsp()
					task.wait()
				end
			end)

			return
		end

		for _, child in pairs(workspace._WorldOrigin.Locations:GetChildren()) do
			pcall(function()
				if child:FindFirstChild("NameEsp") then
					child:FindFirstChild("NameEsp"):Destroy()
				end
			end)
		end
	end

	n7 = bit32.bxor(269873157, (n6 + 3434599460) % 4294967296)
	options.Callback = callback
	addToggle(v11, options)
end

tbl.Esp:AddToggle({
	Name = "Esp Advanced Dealer",
	Description = "",
	Default = false,
	Callback = function(arg)
		advanEsp = arg

		if arg then
			task.spawn(function()
				while advanEsp do
					AdvanFruitEsp()
					task.wait()
				end
			end)

			return
		end

		if workspace:FindFirstChild("Adv") then
			workspace:FindFirstChild("Adv"):Destroy()
		end
	end,
})

tbl.Raids:AddSection("Fruit")

do
	local paragraph11 = tbl.Raids:AddParagraph("Stock Fruit", "Loading...")

	task.spawn(function()
		while task.wait(60) do
			pcall(function()
				paragraph11:SetDesc(getFruitStock())
			end)
		end
	end)

	local v11 = pcall

	local function fn()
		paragraph11:SetDesc(getFruitStock())
	end

	local v12 = bit32.bxor(v7, 361903363)
	v11(fn)

	RandomFF = tbl.Raids:AddToggle({
		Name = "Auto Random Fruit",
		Description = "",
		Default = false,
		Callback = function(randomAuto)
			_G.Random_Auto = randomAuto
			_G.RandomFruitCooldown = nil
		end,
	})

	DropF = tbl.Raids:AddToggle({
		Name = "Auto Drop Fruit",
		Description = "",
		Default = false,
		Callback = function(dropFruit)
			_G.DropFruit = dropFruit
		end,
	})

	StoredF = tbl.Raids:AddToggle({
		Name = "Auto Store Fruit",
		Description = "",
		Default = false,
		Callback = function(storeF)
			_G.StoreF = storeF
		end,
	})

	TwF = tbl.Raids:AddToggle({
		Name = "Auto Tween to Fruit",
		Description = "",
		Default = false,
		Callback = function(twFruits)
			_G.TwFruits = twFruits
		end,
	})

	BringF = tbl.Raids:AddToggle({
		Name = "Auto Collect Fruit",
		Description = "",
		Default = false,
		Callback = function(instanceF)
			_G.InstanceF = instanceF
		end,
	})

	local raids = tbl.Raids
	local v13 = raids
	local addDropdown = raids.AddDropdown

	local options = {
		Name = "Select Fruit Shop",
		Options = {
			"Rocket-Rocket",
			"Spin-Spin",
			"Blade-Blade",
			"Spring-Spring",
			"Bomb-Bomb",
			"Smoke-Smoke",
			"Spike-Spike",
			"Flame-Flame",
			"Ice-Ice",
			"Sand-Sand",
			"Dark-Dark",
			"Eagle-Eagle",
			"Diamond-Diamond",
			"Light-Light",
			"Rubber-Rubber",
			"Ghost-Ghost",
			"Magma-Magma",
			"Quake-Quake",
			"Buddha-Buddha",
			"Love-Love",
			"Creation-Creation",
			"Spider-Spider",
			"Sound-Sound",
			"Phoenix-Phoenix",
			"Portal-Portal",
			"Lightning-Lightning",
			"Pain-Pain",
			"Blizzard-Blizzard",
			"Gravity-Gravity",
			"T-Rex-T-Rex",
			"Mammoth-Mammoth",
			"Dough-Dough",
			"Shadow-Shadow",
			"Venom-Venom",
			"Gas-Gas",
			"Control-Control",
			"Spirit-Spirit",
			"Leopard-Leopard",
			"Yeti-Yeti",
			"Kitsune-Kitsune",
			"Dragon-Dragon",
		},
	}

	local n7 = v8 - 2801360388

	local function callback(selectFruit)
		getgenv().SelectFruit = selectFruit
		if n7 + 445115812 ~= 304846412 then
			return
		end
		n7 = bit32.bxor(n7, 3493924735)
	end

	local v14 = bit32.bxor(v12, 104422909)
	n7 = bit32.bxor(n7, v14)
	options.Callback = callback
	addDropdown(v13, options)
end

tbl.Raids:AddToggle({
	Name = "Auto Buy Fruit Shop",
	Default = false,
	Callback = function(autoBuyFruitSniper)
		getgenv().AutoBuyFruitSniper = autoBuyFruitSniper
	end,
})

tbl.Raids:AddSection("Raid")

DungeonTables = {
	"Flame",
	"Ice",
	"Quake",
	"Light",
	"Dark",
	"String",
	"Rumble",
	"Magma",
	"Human: Buddha",
	"Sand",
	"Bird: Phoenix",
	"Dough",
}

local n7 = n6 // v

Q = tbl.Raids:AddDropdown({
	Name = "Select Chip",
	Description = "",
	Options = DungeonTables,
	Callback = function(selectChip)
		_G.SelectChip = selectChip
	end,
})

Q = tbl.Raids:AddToggle({
	Name = "Auto Select Raid Chip",
	Description = "",
	Default = false,
	Callback = function(autoSelectDungeon)
		_G.AutoSelectDungeon = autoSelectDungeon
	end,
})

do
	local raids = tbl.Raids
	local v11 = raids
	local addToggle = raids.AddToggle
	local options = { Name = "Get Fruit In Inventory Below 1M", Default = false }
	local n8 = n7 + 529170233

	local function callback(autoGetFruit)
		local genv = getgenv()

		if bit32.bxor(n8, 45339364) ~= 298149929 then
			n8 = bit32.bxor(n8, 1738359105)
		end

		genv.AutoGetFruit = autoGetFruit
	end

	local v12 = bit32.bxor(v, 72412093)
	n8 = bit32.bxor(n8, v12)
	options.Callback = callback
	addToggle(v11, options)
end

AutoChipBeli = tbl.Raids:AddToggle({
	Name = "Auto Buy Chip",
	Description = "",
	Default = false,
	Callback = function(autoChipBeli)
		_G.AutoChipBeli = autoChipBeli
	end,
})

AutoChipFruit = tbl.Raids:AddToggle({
	Name = "Auto Buy Chip Fruit",
	Description = "",
	Default = false,
	Callback = function(autoChipFruit)
		_G.AutoChipFruit = autoChipFruit
	end,
})

StartR = tbl.Raids:AddToggle({
	Name = "Auto Start Raid",
	Description = "",
	Default = false,
	Callback = function(autoStartRaid)
		_G.Auto_StartRaid = autoStartRaid
	end,
})

Raiding = tbl.Raids:AddToggle({
	Name = "Auto Raid + Next Island",
	Description = "",
	Default = false,
	Callback = function(raiding)
		_G.Raiding = raiding
	end,
})

KillAuraRaid = tbl.Raids:AddToggle({
	Name = "Kill Aura (Island 4 & 5)",
	Description = "",
	Default = false,
	Callback = function(killAuraRaid)
		_G.KillAuraRaid = killAuraRaid
	end,
})

tbl.Raids:AddToggle({
	Name = "Auto Awakening",
	Description = "",
	Default = false,
	Callback = function(autoAwakener)
		_G.Auto_Awakener = autoAwakener
	end,
})

tbl.Raids:AddToggle({
	Name = "Teleport To Lab",
	Default = false,
	Callback = function(tpLab)
		_G.TpLab = tpLab

		while _G.TpLab do
			wait()

			if _G.TpLab then
				if World2 and _G.TpLab then
					_tp(CFrame.new(-6438.73535, 250.645355, -4501.50684))
				elseif World3 and _G.TpLab then
					_tp(CFrame.new(-5046, 314, -2960))
				end
			end
		end
	end,
})

tbl.Raids:AddSection("Law")

tbl.Raids:AddButton({
	Name = "Buy Chip Law",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("BlackbeardReward", "Microchip", "2")
	end,
})

do
	local raids = tbl.Raids
	local v11 = raids
	local addButton = raids.AddButton
	local options = { Name = "Start Law", Description = "" }
	local n8 = 396787746

	local function callback()
		local v12 = fireclickdetector
		local main = workspace.Map.CircleIsland.RaidSummon.Button.Main

		if n8 == 57954201 then
			n8 = 1289199320
		end

		v12(main.ClickDetector)
	end

	local v12 = bit32.bxor(v, 251068965)
	n8 = bit32.bxor(396787746, v12)
	options.Callback = callback
	addButton(v11, options)
end

tbl.Raids:AddToggle({
	Name = "Auto Buy Microchip Law",
	Description = "",
	Default = false,
	Callback = function(autoBuyMicrochipLaw)
		getgenv().AutoBuyMicrochipLaw = autoBuyMicrochipLaw
	end,
})

tbl.Raids:AddToggle({
	Name = "Auto Start Law",
	Description = "",
	Default = false,
	Callback = function(autoStartLawRaids)
		getgenv().AutoStartLawRaids = autoStartLawRaids
	end,
})

local v11 = bit32.bxor(v8, 2741280497)

tbl.Raids:AddToggle({
	Name = "Auto Kill Law",
	Description = "",
	Default = false,
	Callback = function(autoLawKak)
		_G.AutoLawKak = autoLawKak
	end,
})

tbl.Raids:AddSection("Dungeon")

tbl.Raids:AddToggle({
	Name = "Auto Dungeon",
	Description = "",
	Default = false,
	Callback = function(autoFarmDungeon)
		_G.AutoFarmDungeon = autoFarmDungeon
	end,
})

tbl.Raids:AddToggle({
	Name = "TP Exit (1)",
	Default = false,
	Callback = function(tpFloor1)
		_G.TPFloor1 = tpFloor1
	end,
})

tbl.Raids:AddToggle({
	Name = "TP Exit (2)",
	Default = false,
	Callback = function(tpFloor2)
		_G.TPFloor2 = tpFloor2
	end,
})

tbl.Raids:AddToggle({
	Name = "TP Exit (3)",
	Default = false,
	Callback = function(tpFloor3)
		_G.TPFloor3 = tpFloor3
	end,
})

tbl.Raids:AddToggle({
	Name = "TP Exit (4)",
	Default = false,
	Callback = function(tpFloor4)
		_G.TPFloor4 = tpFloor4
	end,
})

tbl.Combat:AddSection("Combat")
local paragraph11 = tbl.Combat:AddParagraph("All Players On Server", "")

spawn(function()
	while wait(Sec) do
		pcall(function()
			local n8 = #game:GetService("Players"):GetPlayers()
			if n8 ~= 12 then
				paragraph11:SetDesc("All Players : " .. n8 .. " / 12")
				return
			end
			paragraph11:SetDesc("All Players : " .. n8 .. " / 12 [Max]")
		end)
	end
end)

local paragraph12 = tbl.Combat:AddParagraph("Aimbot Status", "")

Checking_AimStatus = function()
	if _G.AimCam then
		return "Aimbot Camera"
	end

	if _G.AimbotGun then
		return "Aimbot Guns"
	end
	return ""
end

spawn(function()
	while wait(0.2) do
		pcall(function()
			if _G.AimMethod then
				if _G.AimCam or _G.AimbotGun then
					paragraph12:SetDesc("Aimbot - " .. Checking_AimStatus() .. " : True")
					return
				end
				paragraph12:SetDesc("Aimbot - Skills : True")
				return
			end

			paragraph12:SetDesc("Aimbot - Skills : False")
		end)
	end
end)

tbl.Combat:AddDropdown({
	Name = "Select Players",
	Description = "",
	Options = PlrList,
	Callback = function(playersList)
		_G.PlayersList = playersList
	end,
})

tbl.Combat:AddToggle({
	Name = "Teleport To Select Players",
	Description = "",
	Default = false,
	Callback = function(tpPly)
		_G.TpPly = tpPly
	end,
})

tbl.Combat:AddToggle({
	Name = "Spectate Select Players",
	Description = "",
	Default = false,
	Callback = function(arg)
		SpectatePlys = arg
	end,
})

tbl.Combat:AddDropdown({
	Name = "Select Aim Method",
	Description = "",
	Options = { "Aim Player", "Nearest Aim" },
	Callback = function(arg)
		ABmethod = arg
	end,
})

do
	local v12 = bit32.band(n7, 735878403)

	tbl.Combat:AddToggle({
		Name = "Aimbot Method Skills",
		Description = "",
		Default = false,
		Callback = function(aimMethod)
			_G.AimMethod = aimMethod
		end,
	})

	tbl.Combat:AddToggle({
		Name = "Aimbot Camera Closet Players",
		Description = "",
		Default = false,
		Callback = function(aimCam)
			_G.AimCam = aimCam
		end,
	})

	tbl.Combat:AddSection("Quest Player")

	tbl.Combat:AddButton({
		Name = "Get player quest",
		Description = "",
		Callback = function()
			pcall(function()
				game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("PlayerHunter")
			end)
		end,
	})

	tbl.Combat:AddToggle({
		Name = "Auto Get Player Quest",
		Description = "",
		Default = false,
		Callback = function(autoReceivePlayerQuest)
			_G.AutoReceivePlayerQuest = autoReceivePlayerQuest
		end,
	})

	tbl.Combat:AddToggle({
		Name = "Auto Kill Player Quest",
		Default = false,
		Callback = function(autoPlayerHunter)
			_G.AutoPlayerHunter = autoPlayerHunter
			if autoPlayerHunter then
				return
			end
			Useskill = false
		end,
	})

	tbl.Combat:AddToggle({
		Name = "Auto Enable PvP",
		Description = "",
		Default = false,
		Callback = function(autoPvP)
			_G.AutoPvP = autoPvP
		end,
	})

	tbl.Combat:AddToggle({
		Name = "Auto Safe Mode",
		Default = false,
		Callback = function(safeMode)
			_G.SafeMode = safeMode
		end,
	})

	tbl.Combat:AddSection("Local Player Setting")

	tbl.Combat:AddToggle({
		Name = "Enable Fly",
		Default = false,
		Callback = function(arg)
			toggleFly(arg)
		end,
	})

	tbl.Combat:AddSlider({
		Name = "Speed Fly Mode",
		Min = 10,
		Max = 200,
		Default = 50,
		Callback = function(arg)
			updateFlySpeed(arg)
		end,
	})

	tbl.Combat:AddToggle({
		Name = "Dash No Cooldown",
		Default = false,
		Callback = function(dodgeNoCD)
			getgenv().DodgeNoCD = dodgeNoCD
		end,
	})

	tbl.Combat:AddToggle({
		Name = "Instance Mink V3 [ INF ]",
		Description = "",
		Default = false,
		Callback = function(arg)
			InfAblities = arg
		end,
	})

	tbl.Combat:AddToggle({
		Name = "Instance Energy [ INF ]",
		Description = "",
		Default = false,
		Callback = function(arg)
			infEnergy = arg

			if arg then
				getInfinity_Ability("Energy", infEnergy)
			end
		end,
	})

	tbl.Combat:AddToggle({
		Name = "Instance Soru [ INF ]",
		Description = "",
		Default = false,
		Callback = function(infSoru)
			_G.InfSoru = infSoru

			if infSoru then
				getInfinity_Ability("Soru", _G.InfSoru)
			end
		end,
	})

	local combat = tbl.Combat
	local v13 = combat
	local addToggle = combat.AddToggle
	local options = { Name = "Instance Observation Range [ INF ]", Description = "", Default = false }
	local v14 = bit32.bxor(v, 73268530)

	local function callback(infiniteObRange)
		_G.InfiniteObRange = infiniteObRange

		if bit32.bxor(v14, 182971744) ~= 53875274 then
			v14 = bit32.bxor(v14, 169911917)
		end

		if infiniteObRange then
			getInfinity_Ability("Observation", _G.InfiniteObRange)
		end
	end

	v14 = bit32.bxor(v14, (v12 - 4208972759) % 4294967296)
	options.Callback = callback
	addToggle(v13, options)
end

do
	local combat = tbl.Combat
	local v12 = combat
	local addToggle = combat.AddToggle
	local options = { Name = "Ignore Same Teams", Description = "", Default = false }
	local n8 = 105909770

	local function callback(noAimTeam)
		_G.NoAimTeam = noAimTeam
		if n8 ~= 478220867 then
			return
		end
		n8 = 2477171690
	end

	n8 = bit32.bxor(105909770, (v11 + 4119109984) % 4294967296)
	options.Callback = callback
	addToggle(v12, options)
end

tbl.Combat:AddToggle({
	Name = "Accept Allies",
	Description = "",
	Default = false,
	Callback = function(acceptAlly)
		_G.AcceptAlly = acceptAlly
	end,
})

tbl.Travel:AddSection("Sea")

tbl.Travel:AddButton({
	Name = "Travel Sea 1",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("TravelMain")
	end,
})

tbl.Travel:AddButton({
	Name = "Travel Sea 2",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("TravelDressrosa")
	end,
})

tbl.Travel:AddButton({
	Name = "Travel Sea 3",
	Description = "",
	Callback = function()
		replicated.Remotes.CommF_:InvokeServer("TravelZou")
	end,
})

tbl.Travel:AddSection("Island")
Location = {}

for _, child in pairs(workspace._WorldOrigin.Locations:GetChildren()) do
	table.insert(Location, child.Name)
end

Travelllll = tbl.Travel:AddDropdown({
	Name = "Select Island",
	Description = "",
	Options = Location,
	Callback = function(island)
		_G.Island = island
	end,
})

GoIsland = tbl.Travel:AddToggle({
	Name = "Auto Teleport",
	Description = "",
	Default = false,
	Callback = function(teleport)
		_G.Teleport = teleport

		if teleport then
			for _, child in pairs(workspace._WorldOrigin.Locations:GetChildren()) do
				if child.Name == _G.Island then
					while true do
						wait()
						_tp(child.CFrame * CFrame.new(0, 30, 0))
						local teleport2 = _G.Teleport
						local flag = not teleport2

						if teleport2 then
							if Root.CFrame ~= child.CFrame then
								continue
							end
							break
						end

						if flag then
							break
						end
					end
				end
			end
		end
	end,
})

tbl.Travel:AddSection("Portal")
Location_Portal = { "Sky", "UnderWater" }

PortalTP = tbl.Travel:AddDropdown({
	Name = "Select Portal",
	Options = Location_Portal,
	Callback = function(islandPt)
		_G.Island_PT = islandPt
	end,
})

tbl.Travel:AddButton({
	Name = "Teleport Portal",
	Description = "",
	Callback = function()
		if _G.Island_PT == "Sky" then
			replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(-7894, 5547, -380))
			return
		end

		if _G.Island_PT ~= "UnderWater" then
			if _G.Island_PT ~= "SwanRoom" then
				if _G.Island_PT ~= "Cursed Ship" then
					if _G.Island_PT ~= "Castle On The Sea" then
						if _G.Island_PT ~= "Mansion Cafe" then
							if _G.Island_PT ~= "Hydra Teleport" then
								if _G.Island_PT ~= "Canvendish Room" then
									if _G.Island_PT ~= "Temple of Time" then
										return
									end
									replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(28310.0234, 14895.1123, 109.456741, -0.469690144, -2.85620132e-08, -0.882831335, -3.23509219e-08, 1, -1.51411736e-08, 0.882831335, 2.14487486e-08, -0.469690144))
									return
								end

								replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(5314.5464, 22.56222, -127.06755))
								return
							end

							replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(5643.4526, 1013.0858, -340.51025))
							return
						end

						replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(-12471.17, 374.94025, -7551.6777))
						return
					end

					replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(-5097.93164, 316.447021, -3142.66602, -0.405007899, -4.31682743e-08, 0.914313197, -1.90943332e-08, 1, 3.8755779e-08, -0.914313197, -1.76180437e-09, -0.405007899))
					return
				end

				replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(923, 126, 32852))
				return
			end

			replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(2285, 15, 905))
			return
		end

		replicated.Remotes.CommF_:InvokeServer("requestEntrance", Vector3.new(61163, 11, 1819))
	end,
})

tbl.Travel:AddSection("NPC")
local v12, v13, v14 = pairs(replicated.NPCs:GetChildren())
local v15 = table.pack(__1())
local v16 = v15[3]

while true do
	table.insert(NPCList, v16.Name)
	local v17 = table.pack(__1())
	v16 = v17[3]
end
