local Library = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/AuroraX-hash/Lua-Scripts/refs/heads/main/Library/TenzUi_Library(1).lua"
))()

-- Create Window
local Window = Library:CreateWindow({
    Title = "Tenz Hub",
    SubTitle = "Tenz Ui Example",
    MinimizeKey = Enum.KeyCode.RightControl,
    Size = UDim2.fromOffset(750, 480),
})

-- Main Tab
local Main = Window:AddTab({
    Title = "Main"
})

local MainSection = Main:AddSection("Main Features")

MainSection:AddParagraph({
    Title = "Welcome",
    Content = "Welcome to Tenz Hub! This is an example of the Tenz Ui library."
})

MainSection:AddButton({
    Title = "Test Notification",
    Description = "Click to show a notification",
    Callback = function()
        Library:Notify({
            Title = "Tenz Hub",
            Content = "Tenz Ui is working!",
            Duration = 3
        })
    end
})

MainSection:AddToggle("example.toggle", {
    Title = "Example Toggle",
    Description = "A demonstration toggle",
    Default = false,
    Callback = function(Value)
        print("Toggle:", Value)
    end
})

-- Settings Tab
local Settings = Window:AddTab({
    Title = "Settings"
})

local SettingsSection = Settings:AddSection("UI Settings")

SettingsSection:AddSlider("example.slider", {
    Title = "UI Scale",
    Description = "Example slider",
    Min = 50,
    Max = 130,
    Default = 100,
    Rounding = 0,
    Callback = function(Value)
        Library:SetScale(Value / 100)
    end
})

SettingsSection:AddButton({
    Title = "Purple Accent",
    Description = "Set the UI accent color",
    Callback = function()
        Library:SetAccent("Purple")
    end
})

SettingsSection:AddButton({
    Title = "Minimize UI",
    Callback = function()
        Window:Minimize(true)
    end
})

-- About Tab
local About = Window:AddTab({
    Title = "About"
})

local AboutSection = About:AddSection("Information")

AboutSection:AddParagraph({
    Title = "Tenz Ui",
    Content = "A custom purple-themed UI library."
})

AboutSection:AddButton({
    Title = "Destroy UI",
    Description = "Close the interface",
    Callback = function()
        Window:Destroy()
    end
})

-- Select Main Tab
Window:SelectTab(1)

-- Startup Notification
Library:Notify({
    Title = "Tenz Hub",
    Content = "Successfully loaded!",
    Duration = 4
})
