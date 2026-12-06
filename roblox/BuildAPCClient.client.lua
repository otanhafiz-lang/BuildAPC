--!strict
-- BuildAPC client UI v1.0. Place in StarterPlayer > StarterPlayerScripts as LocalScript.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("BuildAPC_Remotes")
local actionRemote = remotes:WaitForChild("Action") :: RemoteFunction
local updateRemote = remotes:WaitForChild("Update") :: RemoteEvent

local C = {
 bg=Color3.fromRGB(12,17,29), panel=Color3.fromRGB(22,31,49), panel2=Color3.fromRGB(29,42,64),
 accent=Color3.fromRGB(43,145,255), cyan=Color3.fromRGB(43,214,220),
 text=Color3.fromRGB(241,245,249), muted=Color3.fromRGB(155,172,194),
 green=Color3.fromRGB(65,205,135), red=Color3.fromRGB(245,95,105),
}
local snapshot:any = nil
local currentTab = "Обзор"
local tabs = {"Обзор","Магазин","Производство","Склад","Исследования","Компания","Финансы"}
local gui = Instance.new("ScreenGui")
gui.Name = "BuildAPC_UI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local function make(className:string, props:{[string]:any}, parent:Instance):Instance
 local obj = Instance.new(className)
 for k,v in pairs(props) do (obj :: any)[k] = v end
 obj.Parent = parent
 return obj
end
local root = make("Frame",{Name="Root",Size=UDim2.fromScale(1,1),BackgroundColor3=C.bg,BorderSizePixel=0},gui)
local top = make("Frame",{Size=UDim2.new(1,0,0,76),BackgroundColor3=C.panel,BorderSizePixel=0},root)
make("TextLabel",{Position=UDim2.fromOffset(22,10),Size=UDim2.fromOffset(260,30),BackgroundTransparency=1,Text="BUILDAPC  /  CORPORATION",Font=Enum.Font.GothamBold,TextSize=19,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left},top)
local stats = make("TextLabel",{Position=UDim2.new(1,-520,0,12),Size=UDim2.fromOffset(500,48),BackgroundTransparency=1,Text="Загрузка профиля…",Font=Enum.Font.GothamSemibold,TextSize=14,TextColor3=C.cyan,TextXAlignment=Enum.TextXAlignment.Right},top)
local sidebar = make("Frame",{Position=UDim2.fromOffset(0,76),Size=UDim2.new(0,190,1,-76),BackgroundColor3=C.panel,BorderSizePixel=0},root)
local content = make("ScrollingFrame",{Name="Content",Position=UDim2.fromOffset(206,94),Size=UDim2.new(1,-222,1,-112),BackgroundColor3=C.panel,BorderSizePixel=0,ScrollBarThickness=7,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y},root)
make("UICorner",{CornerRadius=UDim.new(0,10)},content)
local contentLayout = make("UIListLayout",{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder},content)
make("UIPadding",{PaddingTop=UDim.new(0,14),PaddingBottom=UDim.new(0,16),PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14)},content)
local notice = make("TextLabel",{Position=UDim2.new(0,206,1,-36),Size=UDim2.new(1,-222,0,26),BackgroundTransparency=1,Text="",Font=Enum.Font.Gotham,TextSize=13,TextColor3=C.green,TextXAlignment=Enum.TextXAlignment.Left},root)

local function clearContent()
 for _,child in ipairs(content:GetChildren()) do
  if child ~= contentLayout and not child:IsA("UIPadding") then child:Destroy() end
 end
end
local function label(text:string, height:number?)
 make("TextLabel",{Size=UDim2.new(1,0,0,height or 32),BackgroundTransparency=1,Text=text,Font=Enum.Font.GothamBold,TextSize=18,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true},content)
end
local function card(text:string, detail:string)
 local frame=make("Frame",{Size=UDim2.new(1,0,0,76),BackgroundColor3=C.panel2,BorderSizePixel=0},content)
 make("UICorner",{CornerRadius=UDim.new(0,8)},frame)
 make("TextLabel",{Position=UDim2.fromOffset(13,9),Size=UDim2.new(1,-26,0,24),BackgroundTransparency=1,Text=text,Font=Enum.Font.GothamBold,TextSize=14,TextColor3=C.text,TextXAlignment=Enum.TextXAlignment.Left},frame)
 make("TextLabel",{Position=UDim2.fromOffset(13,35),Size=UDim2.new(1,-26,0,32),BackgroundTransparency=1,Text=detail,Font=Enum.Font.Gotham,TextSize=12,TextColor3=C.muted,TextXAlignment=Enum.TextXAlignment.Left,TextWrapped=true},frame)
end
local function button(text:string, callback:()->())
 local b=make("TextButton",{Size=UDim2.new(1,0,0,38),BackgroundColor3=C.accent,BorderSizePixel=0,AutoButtonColor=true,Text=text,Font=Enum.Font.GothamSemibold,TextSize=13,TextColor3=C.text},content)
 make("UICorner",{CornerRadius=UDim.new(0,7)},b)
 b.Activated:Connect(callback)
 return b
end
local function act(action:string,id:string?)
 local ok, result = pcall(function()
  return actionRemote:InvokeServer({action=action,id=id})
 end)
 if not ok then notice.Text="Ошибка соединения с сервером"; notice.TextColor3=C.red; return end
 notice.Text=result.message or ""
 notice.TextColor3=result.ok and C.green or C.red
end
local function refreshStats()
 if not snapshot then return end
 stats.Text=string.format("$%s   •   %d год   •   Ур. %d   •   Фабрика %d",tostring(snapshot.cash),snapshot.year,snapshot.level,snapshot.factoryLevel)
end
local function render()
 if not snapshot then return end
 clearContent()
 refreshStats()
 label(currentTab.."  /  BuildAPC")
 if currentTab=="Обзор" then
  card("Компания • "..snapshot.year,"Уровень "..snapshot.level.."  |  Сотрудники: "..snapshot.staff.."  |  Фабрика: "..snapshot.factoryLevel)
  card("Финансы","Денег: $"..snapshot.cash.."  |  Выручка всего: $"..snapshot.totalRevenue.."  |  Продано ПК: "..snapshot.totalSales)
  card("Производство","Всего производственных циклов: "..snapshot.productionRuns)
  button("Перейти на следующий год  •  $5 000",function() act("AdvanceYear") end)
  button("Открыть магазин",function() currentTab="Магазин"; render() end)
  button("Улучшить фабрику",function() currentTab="Компания"; render() end)
 elseif currentTab=="Магазин" then
  label("КОМПЛЕКТУЮЩИЕ")
  for id,item in pairs(snapshot.catalog) do
   if snapshot.year >= item.unlock then
    card(item.name.."  •  $"..item.price,item.category.." | В наличии: "..tostring(snapshot.inventory[id] or 0))
    button("Купить "..item.name,function() act("Buy",id) end)
   end
  end
 elseif currentTab=="Производство" then
  label("ВЫПУСК КОМПЬЮТЕРОВ")
  for id,recipe in pairs(snapshot.recipes) do
   card(recipe.name.."  •  Продажа $"..recipe.price,"Готово на складе: "..tostring(snapshot.finished[id] or 0))
   button("Произвести 1 × "..recipe.name,function() act("Produce",id) end)
   button("Продать 1 × "..recipe.name,function() act("Sell",id) end)
  end
 elseif currentTab=="Склад" then
  label("КОМПЛЕКТУЮЩИЕ И ГОТОВАЯ ПРОДУКЦИЯ")
  for id,item in pairs(snapshot.catalog) do
   local count=snapshot.inventory[id] or 0
   if count>0 then card(item.name,"Количество: "..count) end
  end
  for id,recipe in pairs(snapshot.recipes) do card(recipe.name,"Готовых ПК: "..tostring(snapshot.finished[id] or 0)) end
 elseif currentTab=="Исследования" then
  label("ТЕХНОЛОГИЧЕСКОЕ РАЗВИТИЕ")
  local research={{id="GPU_2012",name="Графика нового поколения",cost=4500,year=2012},{id="GPU_2018",name="Современные GPU",cost=12000,year=2018},{id="STORAGE_2018",name="Быстрые накопители",cost=7000,year=2018}}
  for _,tech in ipairs(research) do
   card(tech.name.."  •  "..tech.year,"Стоимость исследования: $"..tech.cost.." | "..(snapshot.research[tech.id] and "Завершено" or "Не изучено"))
   button("Исследовать "..tech.name,function() act("Research",tech.id) end)
  end
 elseif currentTab=="Компания" then
  card("Команда","Сотрудников: "..snapshot.staff.." | Каждый сотрудник увеличивает производственную мощность.")
  button("Нанять сотрудника",function() act("Hire") end)
  card("Фабрика","Уровень "..snapshot.factoryLevel.." | Больше уровень — выше складской лимит и выпуск.")
  button("Улучшить фабрику  •  $"..(snapshot.factoryLevel*9000),function() act("UpgradeFactory") end)
  button("Следующий год",function() act("AdvanceYear") end)
 elseif currentTab=="Финансы" then
  card("Доступные средства","$"..snapshot.cash)
  card("Общая выручка","$"..snapshot.totalRevenue)
  card("Продажи","Всего продано компьютеров: "..snapshot.totalSales)
  card("Опыт компании","XP: "..snapshot.experience.." | Уровень: "..snapshot.level)
 end
end

for index,tab in ipairs(tabs) do
 local b=make("TextButton",{Position=UDim2.fromOffset(10,10+(index-1)*48),Size=UDim2.new(1,-20,0,40),BackgroundColor3=C.panel2,BorderSizePixel=0,Text=tab,Font=Enum.Font.GothamSemibold,TextSize=13,TextColor3=C.text},sidebar)
 make("UICorner",{CornerRadius=UDim.new(0,7)},b)
 b.Activated:Connect(function() currentTab=tab; render() end)
end
updateRemote.OnClientEvent:Connect(function(kind,payload)
 if kind=="Snapshot" then snapshot=payload; render()
 elseif kind=="Notice" then notice.Text=payload.message end
end)
-- Pull the initial state in case the server finished loading before this LocalScript connected.
task.spawn(function()
 local ok, result = pcall(function() return actionRemote:InvokeServer({action="GetSnapshot"}) end)
 if ok and result and result.snapshot then snapshot=result.snapshot; render() end
end)
task.delay(1,function()
 if not snapshot then notice.Text="Подключаемся к серверу…" end
end)
print("[BuildAPC] Client UI loaded.")
