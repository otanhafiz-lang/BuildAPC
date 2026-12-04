local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("BuildAPC"):WaitForChild("Config"))

local remotes = Instance.new("Folder")
remotes.Name = "BuildAPCRemotes"
remotes.Parent = ReplicatedStorage

local updateHud = Instance.new("RemoteEvent")
updateHud.Name = "UpdateHud"
updateHud.Parent = remotes

local function makePart(parent, name, size, position, color, material)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Position = position
    part.Anchored = true
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function buildFactory()
    if workspace:FindFirstChild("BuildAPC_Factory") then return end

    local factory = Instance.new("Model")
    factory.Name = "BuildAPC_Factory"
    factory.Parent = workspace

    makePart(factory, "FactoryFloor", Config.Factory.FloorSize, Vector3.new(0, 0, 0),
        Color3.fromRGB(42, 48, 59), Enum.Material.Concrete)

    makePart(factory, "BackWall", Vector3.new(90, 18, 1), Vector3.new(0, 9, -35),
        Color3.fromRGB(25, 31, 42), Enum.Material.Metal)
    makePart(factory, "LeftWall", Vector3.new(1, 18, 70), Vector3.new(-45, 9, 0),
        Color3.fromRGB(25, 31, 42), Enum.Material.Metal)
    makePart(factory, "RightWall", Vector3.new(1, 18, 70), Vector3.new(45, 9, 0),
        Color3.fromRGB(25, 31, 42), Enum.Material.Metal)

    makePart(factory, "AssemblyDesk", Vector3.new(14, 2, 7), Vector3.new(0, 2, 0),
        Color3.fromRGB(65, 76, 91), Enum.Material.Metal)
    makePart(factory, "DeskTop", Vector3.new(14.5, 0.4, 7.5), Vector3.new(0, 3.2, 0),
        Color3.fromRGB(28, 35, 48), Enum.Material.Metal)

    local sign = makePart(factory, "FactorySign", Vector3.new(24, 5, 0.5), Vector3.new(0, 12, -34.3),
        Color3.fromRGB(20, 120, 190), Enum.Material.Neon)
    local surface = Instance.new("SurfaceGui")
    surface.Face = Enum.NormalId.Front
    surface.Parent = sign
    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "BUILDAPC  |  ASSEMBLY"
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextScaled = true
    label.Parent = surface

    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Собрать компьютер"
    prompt.ObjectText = "Сборочная станция"
    prompt.HoldDuration = 1
    prompt.MaxActivationDistance = 12
    prompt.RequiresLineOfSight = false
    prompt.Parent = factory.AssemblyDesk

    prompt.Triggered:Connect(function(player)
        if player:GetAttribute("IsBuilding") then return end
        local kits = player:GetAttribute("PcKits") or 0
        if kits < 1 then
            updateHud:FireClient(player, "message", "Нет комплектов деталей!")
            return
        end

        player:SetAttribute("IsBuilding", true)
        updateHud:FireClient(player, "message", "Сборка началась...")
        task.wait(Config.BuildSeconds)

        if player.Parent == Players then
            player:SetAttribute("PcKits", kits - 1)
            local cash = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Деньги")
            if cash then cash.Value += Config.PcSalePrice end
            updateHud:FireClient(player, "message", "ПК собран и продан! +" .. Config.PcSalePrice .. " монет")
            updateHud:FireClient(player, "refresh")
        end
        player:SetAttribute("IsBuilding", false)
    end)
end

local function sendHud(player)
    local stats = player:FindFirstChild("leaderstats")
    local cash = stats and stats:FindFirstChild("Деньги")
    updateHud:FireClient(player, "stats", cash and cash.Value or 0, player:GetAttribute("PcKits") or 0, Config.GameYear)
end

Players.PlayerAdded:Connect(function(player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local cash = Instance.new("IntValue")
    cash.Name = "Деньги"
    cash.Value = Config.StartingCash
    cash.Parent = leaderstats

    player:SetAttribute("PcKits", Config.StartingKits)
    player:SetAttribute("IsBuilding", false)

    cash.Changed:Connect(function() sendHud(player) end)
    task.defer(function() sendHud(player) end)
end)

buildFactory()
