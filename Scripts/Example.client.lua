-- Amethyst UI example, raw loader version
local Players = game:GetService("Players")

local URL = "https://raw.githubusercontent.com/AuroraX-hash/Lua-Scripts/refs/heads/main/Tenzui.luau"
local ok, Library = pcall(function()
    return loadstring(game:HttpGet(URL))()
end)
if not ok or type(Library) ~= "table" then
    warn("[AmethystUI] failed to load: " .. tostring(Library))
    return
end

local player = Players.LocalPlayer

-- Optional: map icon names to your uploaded image IDs. Unmapped names show a letter.
-- Library:RegisterIcons({ home = 123456789, settings = 123456789 })

local Window = Library:CreateWindow({
    Title = "Amethyst Hub",
    Subtitle = "Premium edition",
    Theme = "Purple",
    Size = UDim2.fromOffset(600, 450),
    OpenAnimation = "SlideUp",
    -- Logo = "rbxassetid://123456789",
    -- Banner = "rbxassetid://123456789",
    -- Background = "rbxassetid://123456789",
    ToggleKey = Enum.KeyCode.RightShift,
})

-- Main ------------------------------------------------------------
local Main = Window:CreateTab({ Name = "Main", Icon = "home" })
Main:CreateSection():CreateSearchBar({})

local S = Main:CreateSection("Main features")
S:CreateParagraph({ Title = "Welcome", Content = "Press RightShift to hide or show this window." })
S:CreateButton({ Name = "Send notification", Callback = function()
    Window:Notify({ Title = "Hello", Content = "Tap to dismiss.", Duration = 4 })
end })
S:CreateButton({ Name = "Reset character", Confirm = "Your character will respawn.", Callback = function()
    local humanoid = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
    if humanoid then humanoid.Health = 0 end
end })
local bar = S:CreateProgressBar({ Name = "Quest progress", Max = 100, Default = 20 })
S:CreateSlider({ Name = "Set progress", Min = 0, Max = 100, Default = 20, Suffix = "%",
    Callback = function(v) bar:Set(v) end })

-- Player ----------------------------------------------------------
local PlayerTab = Window:CreateTab({ Name = "Player", Icon = "player" })
local P = PlayerTab:CreateSection("Profile")
P:CreateLabel("Signed in as " .. player.Name)
P:CreateImage({ Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=420&h=420",
    Height = 140, ScaleType = Enum.ScaleType.Fit })
P:CreateTextbox({ Name = "Nickname", Placeholder = "Up to 20 characters", MaxLength = 20,
    Flag = "Nickname", Callback = function(v) print("Nickname:", v) end })
P:CreateInput({ Name = "Favorite number", Numeric = true, Flag = "Number" })

-- Visuals ---------------------------------------------------------
local Visuals = Window:CreateTab({ Name = "Visuals", Icon = "eye" })
local V = Visuals:CreateSection("Camera and interface")
V:CreateSlider({ Name = "Field of view", Min = 50, Max = 110, Default = 70, Flag = "FOV",
    Callback = function(v) workspace.CurrentCamera.FieldOfView = v end })
V:CreateDropdown({ Name = "Theme", Options = { "Purple", "Midnight" }, Default = "Purple", Flag = "Theme",
    Callback = function(v) if v then Window:SetTheme(v) end end })
V:CreateColorPicker({ Name = "Accent color", Default = Color3.fromRGB(168, 85, 247), Flag = "Accent",
    Callback = function(c) Window:SetAccent(c) end })
V:CreateSlider({ Name = "UI scale", Min = 70, Max = 130, Default = 100, Step = 5, Suffix = "%",
    Callback = function(v) Window:SetScale(v / 100) end })

-- Settings --------------------------------------------------------
local Settings = Window:CreateTab({ Name = "Settings", Icon = "settings" })
local G = Settings:CreateSection("Controls")
local hint = G:CreateLabel("Extra options are on")
hint:SetVisible(false)
G:CreateToggle({ Name = "Show extra hint", Default = false, Flag = "Hint",
    Callback = function(v) hint:SetVisible(v) end })
G:CreateMultiDropdown({ Name = "HUD items", Options = { "Health", "Coins", "Timer", "Map" },
    Default = { "Health" }, Flag = "Hud",
    Callback = function(list) print("HUD:", table.concat(list, ", ")) end })
G:CreateKeybind({ Name = "Quick action", Default = Enum.KeyCode.F, Flag = "Action",
    Callback = function() print("Quick action") end,
    Changed = function(key) print("Rebound to", key and key.Name or "none") end })
G:CreateToggle({ Name = "Visual effects", Default = true, Flag = "Effects",
    Callback = function(v) Window:SetEffects(v) end })
G:CreateDivider()
G:CreateButton({ Name = "Save settings", Callback = function()
    local ok = Window:SaveConfig("default")
    Window:Notify({ Title = ok and "Settings saved" or "Save failed", Duration = 3 })
end })
G:CreateButton({ Name = "Load settings", Callback = function()
    local ok, reason = Window:LoadConfig("default")
    Window:Notify({ Title = ok and "Settings loaded" or "Load failed", Content = ok and "" or tostring(reason) })
end })

-- Credits ---------------------------------------------------------
local Credits = Window:CreateTab({ Name = "Credits", Icon = "star" })
Credits:CreateSection("About"):CreateParagraph({
    Title = "Amethyst UI " .. Library.Version, Content = "Built with TweenService." })
