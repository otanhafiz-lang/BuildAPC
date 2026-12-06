--!strict
-- BuildAPC playable core v1.0
-- Place in ServerScriptService as Script named BuildAPCServer.
-- All economy mutations are server-authoritative. DataStore requires a published game
-- and "Enable Studio Access to API Services" for Studio testing.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")

local STORE = DataStoreService:GetDataStore("BuildAPC_PlayerData_v1")
local REMOTE_FOLDER_NAME = "BuildAPC_Remotes"
local STARTING_CASH = 25000
local AUTOSAVE_SECONDS = 90
local ACTION_COOLDOWN = 0.25

local Catalog = {
 CPU_BUDGET = {name="Budget CPU", category="CPU", price=650, unlock=2007, power=25},
 CPU_PRO = {name="Creator CPU", category="CPU", price=2200, unlock=2012, power=65},
 GPU_ENTRY = {name="Entry GPU", category="GPU", price=900, unlock=2007, power=35},
 GPU_RTX = {name="RTX-class GPU", category="GPU", price=5200, unlock=2018, power=140},
 RAM_8 = {name="8 GB RAM", category="RAM", price=350, unlock=2007, power=12},
 RAM_16 = {name="16 GB RAM", category="RAM", price=750, unlock=2012, power=24},
 SSD_256 = {name="256 GB SSD", category="Storage", price=500, unlock=2012, power=18},
 SSD_1TB = {name="1 TB SSD", category="Storage", price=1300, unlock=2018, power=30},
 BOARD_BASIC = {name="Basic Motherboard", category="Board", price=700, unlock=2007, power=20},
 CASE_BASIC = {name="Tower Case", category="Case", price=550, unlock=2007, power=10},
 PSU_500 = {name="500W PSU", category="PSU", price=600, unlock=2007, power=18},
 COOLER_AIR = {name="Air Cooler", category="Cooling", price=300, unlock=2007, power=10},
}
local Recipes = {
 StarterPC = {name="Starter PC", components={CPU_BUDGET=1,GPU_ENTRY=1,RAM_8=1,BOARD_BASIC=1,CASE_BASIC=1,PSU_500=1,COOLER_AIR=1}, price=7200, year=2007},
 CreatorPC = {name="Creator PC", components={CPU_PRO=1,GPU_RTX=1,RAM_16=1,BOARD_BASIC=1,CASE_BASIC=1,PSU_500=1,COOLER_AIR=1,SSD_1TB=1}, price=18500, year=2018},
}
local DEFAULT = {
 cash=STARTING_CASH, year=2007, level=1, experience=0, inventory={}, finished={}, staff=0,
 research={}, factoryLevel=1, totalRevenue=0, totalSales=0, productionRuns=0,
}
local profiles: {[number]: any} = {}
local lastAction: {[number]: number} = {}

local function deepCopy(source)
 local out = {}
 for k,v in pairs(source) do
  out[k] = typeof(v) == "table" and deepCopy(v) or v
 end
 return out
end
local function sanitize(raw)
 local data = deepCopy(DEFAULT)
 if typeof(raw) ~= "table" then return data end
 for key, defaultValue in pairs(DEFAULT) do
  local value = raw[key]
  if typeof(defaultValue) == "table" and typeof(value) == "table" then data[key] = value
  elseif typeof(defaultValue) == "number" and typeof(value) == "number" then data[key] = math.max(0, math.floor(value))
  end
 end
 data.year = math.clamp(data.year, 2007, 2035)
 return data
end
local function getSnapshot(data)
 return {
  cash=data.cash, year=data.year, level=data.level, experience=data.experience,
  inventory=data.inventory, finished=data.finished, staff=data.staff,
  factoryLevel=data.factoryLevel, totalRevenue=data.totalRevenue,
  totalSales=data.totalSales, productionRuns=data.productionRuns,
  catalog=Catalog, recipes=Recipes,
 }
end

local remotes = ReplicatedStorage:FindFirstChild(REMOTE_FOLDER_NAME) or Instance.new("Folder")
remotes.Name = REMOTE_FOLDER_NAME
remotes.Parent = ReplicatedStorage
local actionRemote = remotes:FindFirstChild("Action") or Instance.new("RemoteFunction")
actionRemote.Name = "Action"
actionRemote.Parent = remotes
local updateRemote = remotes:FindFirstChild("Update") or Instance.new("RemoteEvent")
updateRemote.Name = "Update"
updateRemote.Parent = remotes

local function notify(player, message, ok)
 updateRemote:FireClient(player, "Notice", {message=message, ok=ok == true})
end
local function sync(player)
 local data = profiles[player.UserId]
 if data then updateRemote:FireClient(player, "Snapshot", getSnapshot(data)) end
end
local function save(player)
 local data = profiles[player.UserId]
 if not data then return end
 local payload = deepCopy(data)
 local ok, err = pcall(function()
  STORE:UpdateAsync("u_"..player.UserId, function() return payload end)
 end)
 if not ok then warn("[BuildAPC] Save failed for "..player.Name..": "..tostring(err)) end
end
local function addXP(data, amount)
 data.experience += amount
 local required = data.level * 500
 while data.experience >= required do
  data.experience -= required
  data.level += 1
  data.cash += 1500
  required = data.level * 500
 end
end
local function takeComponents(data, required)
 for id, amount in pairs(required) do
  if (data.inventory[id] or 0) < amount then return false, Catalog[id] and Catalog[id].name or id end
 end
 for id, amount in pairs(required) do data.inventory[id] -= amount end
 return true
end
local function perform(player, request)
 local data = profiles[player.UserId]
 if not data then return {ok=false,message="Профиль ещё загружается"} end
 if typeof(request) ~= "table" or typeof(request.action) ~= "string" then
  return {ok=false,message="Некорректный запрос"}
 end
 local now = os.clock()
 if now - (lastAction[player.UserId] or 0) < ACTION_COOLDOWN then
  return {ok=false,message="Слишком часто. Подожди немного."}
 end
 lastAction[player.UserId] = now
 local action = request.action
 if action == "GetSnapshot" then return {ok=true, snapshot=getSnapshot(data)} end
 local id = typeof(request.id) == "string" and request.id or ""
 local item = Catalog[id]

 if action == "Buy" then
  if not item then return {ok=false,message="Такого товара нет"} end
  if data.year < item.unlock then return {ok=false,message="Эта технология ещё не открыта"} end
  if data.cash < item.price then return {ok=false,message="Недостаточно денег"} end
  data.cash -= item.price
  data.inventory[id] = (data.inventory[id] or 0) + 1
  addXP(data, 10)
  return {ok=true,message="Куплено: "..item.name}
 elseif action == "Produce" then
  local recipe = Recipes[id]
  if not recipe then return {ok=false,message="Неизвестная сборка"} end
  if data.year < recipe.year then return {ok=false,message="Сборка пока недоступна"} end
  local capacity = 2 + data.factoryLevel * 2 + data.staff
  if (data.finished[id] or 0) >= capacity * 5 then return {ok=false,message="Склад готовой продукции заполнен"} end
  local ok, missing = takeComponents(data, recipe.components)
  if not ok then return {ok=false,message="Не хватает: "..missing} end
  data.finished[id] = (data.finished[id] or 0) + 1
  data.productionRuns += 1
  addXP(data, 35)
  return {ok=true,message=recipe.name.." произведён"}
 elseif action == "Sell" then
  local recipe = Recipes[id]
  if not recipe or (data.finished[id] or 0) < 1 then return {ok=false,message="Нет готового ПК для продажи"} end
  data.finished[id] -= 1
  data.cash += recipe.price
  data.totalRevenue += recipe.price
  data.totalSales += 1
  addXP(data, 75)
  return {ok=true,message=recipe.name.." продан за $"..recipe.price}
 elseif action == "Hire" then
  local cost = 1200 + data.staff * 450
  if data.cash < cost then return {ok=false,message="Не хватает денег на найм"} end
  data.cash -= cost
  data.staff += 1
  addXP(data, 25)
  return {ok=true,message="Сотрудник нанят. Зарплата: $"..(100 + data.staff * 25).."/мин игрового времени"}
 elseif action == "Research" then
  local research = {GPU_2012={year=2012,cost=4500,label="Графика нового поколения"}, GPU_2018={year=2018,cost=12000,label="Современные GPU"}, STORAGE_2018={year=2018,cost=7000,label="Быстрые накопители"}}
  local tech = research[id]
  if not tech then return {ok=false,message="Исследование не найдено"} end
  if data.research[id] then return {ok=false,message="Уже исследовано"} end
  if data.cash < tech.cost then return {ok=false,message="Недостаточно денег"} end
  data.cash -= tech.cost
  data.research[id] = true
  data.year = math.max(data.year, tech.year)
  addXP(data, 150)
  return {ok=true,message="Исследование завершено: "..tech.label}
 elseif action == "UpgradeFactory" then
  local cost = data.factoryLevel * 9000
  if data.cash < cost then return {ok=false,message="Недостаточно денег на расширение фабрики"} end
  data.cash -= cost
  data.factoryLevel += 1
  addXP(data, 200)
  return {ok=true,message="Фабрика улучшена до уровня "..data.factoryLevel}
 elseif action == "AdvanceYear" then
  if data.cash < 5000 then return {ok=false,message="Для перехода года нужно $5 000"} end
  if data.year >= 2035 then return {ok=false,message="Достигнут предел временной шкалы"} end
  data.cash -= 5000
  data.year += 1
  addXP(data, 100)
  return {ok=true,message="Наступил "..data.year.." год"}
 end
 return {ok=false,message="Неизвестное действие"}
end

actionRemote.OnServerInvoke = function(player, request)
 local ok, result = pcall(perform, player, request)
 if not ok then
  warn("[BuildAPC] Action error: "..tostring(result))
  return {ok=false,message="Внутренняя ошибка. Попробуй ещё раз."}
 end
 sync(player)
 return result
end

Players.PlayerAdded:Connect(function(player)
 local raw
 local ok, err = pcall(function() raw = STORE:GetAsync("u_"..player.UserId) end)
 if not ok then warn("[BuildAPC] Load failed: "..tostring(err)) end
 profiles[player.UserId] = sanitize(raw)
 sync(player)
end)
Players.PlayerRemoving:Connect(function(player)
 save(player)
 profiles[player.UserId] = nil
 lastAction[player.UserId] = nil
end)
task.spawn(function()
 while true do
  task.wait(AUTOSAVE_SECONDS)
  for _, player in ipairs(Players:GetPlayers()) do task.spawn(save, player) end
 end
end)
game:BindToClose(function()
 for _, player in ipairs(Players:GetPlayers()) do save(player) end
 task.wait(2)
end)
print("[BuildAPC] Server core loaded.")
