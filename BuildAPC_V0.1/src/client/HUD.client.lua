local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local updateHud = ReplicatedStorage:WaitForChild("BuildAPCRemotes"):WaitForChild("UpdateHud")

local gui = Instance.new("ScreenGui")
gui.Name = "BuildAPC_HUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local panel = Instance.new("Frame")
panel.Name = "StatusPanel"
panel.Size = UDim2.fromOffset(310, 118)
panel.Position = UDim2.fromOffset(18, 18)
panel.BackgroundColor3 = Color3.fromRGB(19, 25, 36)
panel.BackgroundTransparency = 0.08
panel.BorderSizePixel = 0
panel.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = panel

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 30)
title.Position = UDim2.fromOffset(12, 8)
title.BackgroundTransparency = 1
title.Text = "BUILDAPC  •  ФАБРИКА"
title.TextColor3 = Color3.fromRGB(95, 190, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local stats = Instance.new("TextLabel")
stats.Size = UDim2.new(1, -24, 0, 48)
stats.Position = UDim2.fromOffset(12, 42)
stats.BackgroundTransparency = 1
stats.Text = "Загрузка..."
stats.TextColor3 = Color3.fromRGB(240, 244, 250)
stats.Font = Enum.Font.Gotham
stats.TextSize = 15
stats.TextXAlignment = Enum.TextXAlignment.Left
stats.TextYAlignment = Enum.TextYAlignment.Top
stats.Parent = panel

local message = Instance.new("TextLabel")
message.Size = UDim2.new(0, 460, 0, 42)
message.Position = UDim2.new(0.5, -230, 1, -70)
message.BackgroundColor3 = Color3.fromRGB(19, 25, 36)
message.BackgroundTransparency = 0.12
message.TextColor3 = Color3.new(1, 1, 1)
message.Font = Enum.Font.GothamMedium
message.TextSize = 16
message.Visible = false
message.Parent = gui
local messageCorner = Instance.new("UICorner")
messageCorner.CornerRadius = UDim.new(0, 10)
messageCorner.Parent = message

local function showMessage(text)
    message.Text = text
    message.Visible = true
    task.delay(3, function()
        message.Visible = false
    end)
end

updateHud.OnClientEvent:Connect(function(kind, a, b, c)
    if kind == "stats" then
        stats.Text = string.format("Баланс: %s монет\nКомплекты: %d   |   Год: %d", tostring(a), b, c)
    elseif kind == "message" then
        showMessage(a)
    elseif kind == "refresh" then
        local cash = player:WaitForChild("leaderstats"):WaitForChild("Деньги").Value
        stats.Text = string.format("Баланс: %s монет\nКомплекты: %d   |   Год: %d", tostring(cash), player:GetAttribute("PcKits") or 0, 2026)
    end
end)
