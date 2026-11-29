-- BuildAPC Developer Tools
-- Offline Roblox Studio plugin. No HTTP requests, API keys, or external services.
-- Version: 1.0.0

assert(plugin, "BuildAPC Developer Tools must be run as a Studio plugin.")

local Selection = game:GetService("Selection")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local TOOLBAR_NAME = "BuildAPC Tools"
local WIDGET_ID = "BuildAPCDeveloperTools_v1"
local WIDGET_TITLE = "BuildAPC Developer Tools"

local COLORS = {
    background = Color3.fromRGB(17, 24, 39),
    panel = Color3.fromRGB(31, 41, 55),
    panelAlt = Color3.fromRGB(24, 33, 49),
    text = Color3.fromRGB(243, 244, 246),
    muted = Color3.fromRGB(156, 163, 175),
    accent = Color3.fromRGB(59, 130, 246),
    green = Color3.fromRGB(34, 197, 94),
    amber = Color3.fromRGB(245, 158, 11),
    red = Color3.fromRGB(239, 68, 68),
}

local function create(className, properties, parent)
    local object = Instance.new(className)
    for property, value in pairs(properties or {}) do
        object[property] = value
    end
    object.Parent = parent
    return object
end

local toolbar = plugin:CreateToolbar(TOOLBAR_NAME)
local toolbarButton = toolbar:CreateButton(
    "OpenBuildAPCDeveloperTools",
    "Open offline diagnostics and maintenance tools for BuildAPC",
    ""
)
toolbarButton.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(
    Enum.InitialDockState.Right,
    false,
    false,
    390,
    640,
    320,
    440
)

local widget = plugin:CreateDockWidgetPluginGuiAsync(WIDGET_ID, widgetInfo)
widget.Title = WIDGET_TITLE

local root = create("Frame", {
    Name = "Root",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = COLORS.background,
    BorderSizePixel = 0,
}, widget)

local header = create("Frame", {
    Name = "Header",
    Size = UDim2.new(1, 0, 0, 66),
    BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0,
}, root)
create("TextLabel", {
    Name = "Title",
    Position = UDim2.fromOffset(16, 9),
    Size = UDim2.new(1, -32, 0, 26),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "BuildAPC  /  DEV TOOLS",
    TextColor3 = COLORS.text,
    TextSize = 17,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)
create("TextLabel", {
    Name = "Subtitle",
    Position = UDim2.fromOffset(17, 36),
    Size = UDim2.new(1, -34, 0, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    Text = "Offline project diagnostics • v1.0.0",
    TextColor3 = COLORS.muted,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)

local statusLabel = create("TextLabel", {
    Name = "Status",
    Position = UDim2.fromOffset(12, 75),
    Size = UDim2.new(1, -24, 0, 37),
    BackgroundColor3 = COLORS.panelAlt,
    BorderSizePixel = 0,
    Font = Enum.Font.GothamMedium,
    Text = "Ready. Run a project scan to begin.",
    TextColor3 = COLORS.text,
    TextSize = 12,
    TextWrapped = true,
    TextXAlignment = Enum.TextXAlignment.Left,
}, root)
create("UICorner", {CornerRadius = UDim.new(0, 7)}, statusLabel)
create("UIPadding", {
    PaddingLeft = UDim.new(0, 11),
    PaddingRight = UDim.new(0, 8),
}, statusLabel)

local actions = create("Frame", {
    Name = "Actions",
    Position = UDim2.fromOffset(12, 120),
    Size = UDim2.new(1, -24, 0, 184),
    BackgroundTransparency = 1,
}, root)
create("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, actions)

local resultsTitle = create("TextLabel", {
    Name = "ResultsTitle",
    Position = UDim2.fromOffset(14, 312),
    Size = UDim2.new(1, -28, 0, 22),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    Text = "REPORT",
    TextColor3 = COLORS.muted,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
}, root)

local results = create("ScrollingFrame", {
    Name = "Results",
    Position = UDim2.fromOffset(12, 338),
    Size = UDim2.new(1, -24, 1, -350),
    BackgroundColor3 = COLORS.panelAlt,
    BorderSizePixel = 0,
    ScrollBarThickness = 6,
    ScrollBarImageColor3 = COLORS.muted,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, root)
create("UICorner", {CornerRadius = UDim.new(0, 7)}, results)
local resultsContent = create("Frame", {
    Name = "Content",
    Position = UDim2.fromOffset(8, 8),
    Size = UDim2.new(1, -16, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
}, results)
local resultsLayout = create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, resultsContent)

local function setStatus(message, color)
    statusLabel.Text = message
    statusLabel.TextColor3 = color or COLORS.text
end

local function clearResults()
    for _, child in ipairs(resultsContent:GetChildren()) do
        if child ~= resultsLayout then
            child:Destroy()
        end
    end
end

local function addResult(title, detail, severity)
    local color = COLORS.accent
    if severity == "warning" then
        color = COLORS.amber
    elseif severity == "error" then
        color = COLORS.red
    elseif severity == "success" then
        color = COLORS.green
    end

    local card = create("Frame", {
        Name = "ReportCard",
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 0,
    }, resultsContent)
    create("UICorner", {CornerRadius = UDim.new(0, 6)}, card)
    create("Frame", {
        Name = "Accent",
        Size = UDim2.new(0, 3, 1, 0),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
    }, card)
    local body = create("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(1, -20, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
    }, card)
    create("TextLabel", {
        Name = "Heading",
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = COLORS.text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, body)
    create("TextLabel", {
        Name = "Detail",
        Position = UDim2.fromOffset(0, 21),
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = detail,
        TextColor3 = COLORS.muted,
        TextSize = 11,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
    }, body)
    card.Size = UDim2.new(1, 0, 0, 0)
end

local function safeFullName(instance)
    local ok, result = pcall(function()
        return instance:GetFullName()
    end)
    return ok and result or instance.Name
end

local function isCharacterPart(part)
    local ancestor = part.Parent
    while ancestor and ancestor ~= workspace do
        if ancestor:IsA("Model") and ancestor:FindFirstChildOfClass("Humanoid") then
            return true
        end
        ancestor = ancestor.Parent
    end
    return false
end

local function getUnanchoredWorkspaceParts()
    local parts = {}
    for _, item in ipairs(workspace:GetDescendants()) do
        if item:IsA("BasePart") and not item.Anchored and not isCharacterPart(item) then
            table.insert(parts, item)
        end
    end
    return parts
end

local function runSafely(label, callback)
    local ok, err = pcall(callback)
    if not ok then
        setStatus(label .. " failed. See Output for details.", COLORS.red)
        warn("[BuildAPC Developer Tools] " .. tostring(err))
        addResult("Tool error", tostring(err), "error")
    end
end

local function addAction(text, order, callback, color)
    local button = create("TextButton", {
        Name = "Action_" .. tostring(order),
        Size = UDim2.new(1, 0, 0, 31),
        LayoutOrder = order,
        BackgroundColor3 = color or COLORS.panel,
        BorderSizePixel = 0,
        AutoButtonColor = true,
        Font = Enum.Font.GothamSemibold,
        Text = text,
        TextColor3 = COLORS.text,
        TextSize = 11,
    }, actions)
    create("UICorner", {CornerRadius = UDim.new(0, 6)}, button)
    button.Activated:Connect(function()
        runSafely(text, callback)
    end)
    return button
end

local function scanProject()
    clearResults()
    setStatus("Scanning the place…", COLORS.accent)

    local descendants = game:GetDescendants()
    local partCount = 0
    local modelCount = 0
    local scriptCount = 0
    local remoteCount = 0
    local promptCount = 0
    local disabledScripts = {}
    local emptyPrompts = {}
    local outOfBounds = {}
    local namedModelsWithoutPrimary = {}

    for _, item in ipairs(descendants) do
        if item:IsA("BasePart") then
            partCount += 1
            if item:IsDescendantOf(workspace) then
                local p = item.Position
                if math.abs(p.X) > 5000 or math.abs(p.Y) > 5000 or math.abs(p.Z) > 5000 then
                    table.insert(outOfBounds, item)
                end
            end
        elseif item:IsA("Model") then
            modelCount += 1
            local lowerName = item.Name:lower()
            local isBuildAPCModel =
                string.find(lowerName, "office", 1, true)
                or string.find(lowerName, "workbench", 1, true)
                or string.find(lowerName, "workshop", 1, true)
                or string.find(lowerName, "computer", 1, true)
                or string.find(lowerName, "pc", 1, true)
                or string.find(lowerName, "case", 1, true)
            if isBuildAPCModel and not item.PrimaryPart then
                table.insert(namedModelsWithoutPrimary, item)
            end
        elseif item:IsA("LuaSourceContainer") then
            scriptCount += 1
            local ok, disabled = pcall(function()
                return item.Disabled
            end)
            if ok and disabled then
                table.insert(disabledScripts, item)
            end
        elseif item:IsA("RemoteEvent") or item:IsA("RemoteFunction") then
            remoteCount += 1
        elseif item:IsA("ProximityPrompt") then
            promptCount += 1
            if item.ActionText == "" or item.ObjectText == "" then
                table.insert(emptyPrompts, item)
            end
        end
    end

    local looseParts = getUnanchoredWorkspaceParts()

    addResult("Place overview", string.format(
        "%d instances scanned\n%d parts • %d models • %d scripts • %d remotes • %d prompts",
        #descendants, partCount, modelCount, scriptCount, remoteCount, promptCount
    ), "success")

    if #looseParts > 0 then
        addResult("Unanchored parts in Workspace: " .. #looseParts,
            "These parts use physics and may move or fall. Some may be intentional. Use “Select unanchored parts” to review them.",
            "warning")
    else
        addResult("Unanchored parts", "No unanchored Workspace parts found outside character models.", "success")
    end

    if #disabledScripts > 0 then
        local names = {}
        for index = 1, math.min(#disabledScripts, 8) do
            table.insert(names, safeFullName(disabledScripts[index]))
        end
        addResult("Disabled scripts: " .. #disabledScripts, table.concat(names, "\n"), "warning")
    else
        addResult("Disabled scripts", "No disabled scripts were detected.", "success")
    end

    if #emptyPrompts > 0 then
        local names = {}
        for index = 1, math.min(#emptyPrompts, 8) do
            table.insert(names, safeFullName(emptyPrompts[index]))
        end
        addResult("Proximity prompts with blank labels: " .. #emptyPrompts,
            table.concat(names, "\n"), "warning")
    else
        addResult("Proximity prompts", "No prompts with blank ActionText/ObjectText were found.", "success")
    end

    if #outOfBounds > 0 then
        local names = {}
        for index = 1, math.min(#outOfBounds, 8) do
            table.insert(names, safeFullName(outOfBounds[index]))
        end
        addResult("Parts beyond ±5,000 studs: " .. #outOfBounds,
            "Check whether these parts were moved outside the intended map area.\n" .. table.concat(names, "\n"),
            "warning")
    else
        addResult("Map bounds", "No Workspace parts beyond ±5,000 studs were detected.", "success")
    end

    if #namedModelsWithoutPrimary > 0 then
        local names = {}
        for index = 1, math.min(#namedModelsWithoutPrimary, 8) do
            table.insert(names, safeFullName(namedModelsWithoutPrimary[index]))
        end
        addResult("Named build models without PrimaryPart: " .. #namedModelsWithoutPrimary,
            "This is advisory only; not every model needs a PrimaryPart.\n" .. table.concat(names, "\n"),
            "warning")
    else
        addResult("Build model pivots", "No matching models without PrimaryPart were detected.", "success")
    end

    setStatus("Scan complete. Review the report below; warnings may be intentional.", COLORS.green)
end

local function selectUnanchoredParts()
    local parts = getUnanchoredWorkspaceParts()
    Selection:Set(parts)
    clearResults()
    if #parts == 0 then
        addResult("Nothing to select", "No unanchored Workspace parts were found outside character models.", "success")
        setStatus("No unanchored parts found.", COLORS.green)
    else
        addResult("Selected " .. #parts .. " parts",
            "Review the selection in the 3D viewport before changing anything. Some moving parts may be intentional.",
            "warning")
        setStatus("Selected " .. #parts .. " unanchored parts.", COLORS.amber)
    end
end

local function anchorSelectedParts()
    local parts = {}
    for _, item in ipairs(Selection:Get()) do
        if item:IsA("BasePart") and not isCharacterPart(item) and not item.Anchored then
            table.insert(parts, item)
        end
    end

    clearResults()
    if #parts == 0 then
        addResult("No changes made", "Select one or more unanchored parts in Studio first.", "warning")
        setStatus("No eligible selected parts.", COLORS.amber)
        return
    end

    local recording = ChangeHistoryService:TryBeginRecording(
        "BuildAPC_AnchorSelectedParts",
        "Anchor selected parts (BuildAPC Tools)"
    )
    if not recording then
        error("Studio could not start an undo recording. No parts were changed.")
    end

    for _, part in ipairs(parts) do
        part.Anchored = true
    end
    ChangeHistoryService:FinishRecording(recording, Enum.FinishRecordingOperation.Commit)

    addResult("Anchored " .. #parts .. " parts",
        "The change was recorded in Studio history. Press Ctrl+Z to undo it.",
        "success")
    setStatus("Anchored " .. #parts .. " selected parts. Undo is available.", COLORS.green)
end

local function auditOffices()
    clearResults()
    local offices = {}
    for _, item in ipairs(workspace:GetDescendants()) do
        if item:IsA("Model") and string.find(item.Name:lower(), "office", 1, true) then
            table.insert(offices, item)
        end
    end

    table.sort(offices, function(a, b)
        return safeFullName(a) < safeFullName(b)
    end)

    if #offices == 0 then
        addResult("No office models found",
            "No Model with “Office” in its name was found under Workspace. Check the actual office naming/folder structure.",
            "warning")
    else
        local names = {}
        for _, office in ipairs(offices) do
            local partTotal = 0
            for _, child in ipairs(office:GetDescendants()) do
                if child:IsA("BasePart") then
                    partTotal += 1
                end
            end
            table.insert(names, string.format(
                "%s — %d parts%s",
                safeFullName(office),
                partTotal,
                office.PrimaryPart and "" or " — no PrimaryPart"
            ))
        end
        addResult("Office models found: " .. #offices,
            "BuildAPC target: 6 offices. This checks named Models only; it does not prove ownership or gameplay logic.\n\n"
                .. table.concat(names, "\n"),
            #offices == 6 and "success" or "warning")
    end
    setStatus("Office structure audit complete.", COLORS.green)
end

local function auditPurchases()
    clearResults()
    local keywords = {"buy", "purchase", "order", "component", "checkout", "shop"}
    local matches = {}
    local totalRemotes = 0

    for _, item in ipairs(game:GetDescendants()) do
        if item:IsA("RemoteEvent") or item:IsA("RemoteFunction") then
            totalRemotes += 1
            local name = item.Name:lower()
            for _, keyword in ipairs(keywords) do
                if string.find(name, keyword, 1, true) then
                    table.insert(matches, item)
                    break
                end
            end
        end
    end

    if #matches == 0 then
        addResult("No purchase-related remotes found",
            string.format("Checked %d RemoteEvents/RemoteFunctions by name. A purchase system may use different names or another architecture.", totalRemotes),
            "warning")
    else
        local names = {}
        for index = 1, math.min(#matches, 20) do
            table.insert(names, safeFullName(matches[index]) .. " [" .. matches[index].ClassName .. "]")
        end
        addResult("Possible purchase endpoints: " .. #matches,
            "Found by name only; this does not verify that the server handles purchases correctly.\n\n"
                .. table.concat(names, "\n"),
            "success")
        if #matches > 20 then
            addResult("Additional matches", tostring(#matches - 20) .. " more matching remotes were omitted from this display.", "warning")
        end
    end

    addResult("Important limitation",
        "This offline audit does not execute RemoteEvents, simulate purchases, inspect private server behavior, or connect to an API. Test the purchase flow in Studio using a separate test session.",
        "warning")
    setStatus("Purchase system name audit complete; runtime behavior is not verified.", COLORS.green)
end

addAction("01  •  Scan project", 1, scanProject, COLORS.accent)
addAction("02  •  Select unanchored parts", 2, selectUnanchoredParts)
addAction("03  •  Anchor selected parts  (Undo)", 3, anchorSelectedParts, Color3.fromRGB(55, 75, 60))
addAction("04  •  Audit office structure", 4, auditOffices)
addAction("05  •  Audit purchase remotes", 5, auditPurchases)

addResult("Welcome to BuildAPC Developer Tools",
    "Run a scan to inspect the place. The plugin is offline and read-only except for the explicit “Anchor selected parts” action. That action supports Studio Undo (Ctrl+Z).",
    "success")

toolbarButton.Click:Connect(function()
    widget.Enabled = not widget.Enabled
    toolbarButton:SetActive(widget.Enabled)
end)

widget:GetPropertyChangedSignal("Enabled"):Connect(function()
    toolbarButton:SetActive(widget.Enabled)
end)

plugin.Unloading:Connect(function()
    toolbarButton:SetActive(false)
end)

print("[BuildAPC Developer Tools] Loaded successfully.")
