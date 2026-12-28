--==============================================================
-- Can You Pass A Driving Test? Helper - 최종본 v4
-- PlaceId: 91652462379782
-- 실행: Roblox 실행기(executor)에서 전체 붙여넣기 후 Execute
--
-- 탭
--   1) 자동화   : 잔액 표시(leaderstats/Attribute/폴더 자동 감지),
--                 ProximityPrompt 자동클릭, 모든 리모트 0인자 발사
--   2) 전체 리모트 : 게임 전체 리모트 목록 + 새로고침 (클릭 -> 반복 발사)
--   3) 차량     : 맵/ReplicatedStorage 차량 모델 스캔 후 내 앞에 소환
--==============================================================

local function main()

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace         = game:GetService("Workspace")
local UserInputService  = game:GetService("UserInputService")
local LP                = Players.LocalPlayer

--==================== 실행기 호환성 ====================
local unpackSafe = (type(table.unpack) == "function") and table.unpack
    or (type(unpack) == "function") and unpack
    or function(t) return unpack(t) end

local newcclosureSafe = (type(newcclosure) == "function") and newcclosure
    or function(f) return f end

local setreadonlySafe = (type(setreadonly) == "function") and setreadonly
    or function() return end

local tableClear = (type(table.clear) == "function") and table.clear
    or function(t) for k in pairs(t) do t[k] = nil end end

pcall(function()
    if game.PlaceId ~= 91652462379782 then
        warn("[DriveTestHelper] 다른 게임 감지됨. PlaceId=" .. tostring(game.PlaceId))
    end
end)

--==================== GUI 생성 ====================
local playerGui = LP:WaitForChild("PlayerGui")
do
    local old = playerGui:FindFirstChild("DriveTestHelper")
    if old then old:Destroy() end
end

local gui = Instance.new("ScreenGui")
gui.Name = "DriveTestHelper"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 440, 0, 560)
main.Position = UDim2.new(1, -460, 0.5, -280)
main.BackgroundColor3 = Color3.fromRGB(22, 24, 32)
main.BorderSizePixel = 0
main.Active = true
main.Parent = gui
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = main

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 36)
titleBar.BackgroundColor3 = Color3.fromRGB(34, 38, 54)
titleBar.BorderSizePixel = 0
titleBar.Parent = main
local tbCorner = Instance.new("UICorner")
tbCorner.CornerRadius = UDim.new(0, 10)
tbCorner.Parent = titleBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -16, 1, 0)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Driving Test Helper v4"
titleLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 15
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

-- 드래그
do
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            main.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + d.X,
                startPos.Y.Scale, startPos.Y.Offset + d.Y
            )
        end
    end)
end

--==================== 유틸 ====================
local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
    return c
end

local function makeButton(text, parent, color3)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -10, 0, 30)
    b.BackgroundColor3 = color3 or Color3.fromRGB(44, 50, 68)
    b.TextColor3 = Color3.fromRGB(238, 240, 245)
    b.Font = Enum.Font.GothamMedium
    b.TextSize = 13
    b.Text = text
    b.AutoButtonColor = true
    b.Parent = parent
    corner(b, 6)
    return b
end

local function makeList(parent, yOffset)
    local sf = Instance.new("ScrollingFrame")
    sf.Size = UDim2.new(1, -12, 1, -(yOffset or 8))
    sf.Position = UDim2.new(0, 6, 0, yOffset or 8)
    sf.BackgroundTransparency = 1
    sf.BorderSizePixel = 0
    sf.ScrollBarThickness = 6
    sf.CanvasSize = UDim2.new(0, 0, 0, 0)
    sf.AutomaticCanvasSize = Enum.AutomaticCanvasSize.Y
    sf.Parent = parent
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 5)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = sf
    return sf
end

--==================== 탭 페이지 ====================
local tabHolder = Instance.new("Frame")
tabHolder.Size = UDim2.new(1, -12, 0, 30)
tabHolder.Position = UDim2.new(0, 6, 0, 40)
tabHolder.BackgroundTransparency = 1
tabHolder.Parent = main
local tabLayout = Instance.new("UIListLayout")
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 4)
tabLayout.Parent = tabHolder

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -12, 1, -80)
content.Position = UDim2.new(0, 6, 0, 74)
content.BackgroundTransparency = 1
content.Parent = main

local pageAuto = Instance.new("Frame")
pageAuto.Size = UDim2.new(1, 0, 1, 0)
pageAuto.BackgroundTransparency = 1
pageAuto.Parent = content
local autoLayout = Instance.new("UIListLayout")
autoLayout.Padding = UDim.new(0, 6)
autoLayout.SortOrder = Enum.SortOrder.LayoutOrder
autoLayout.Parent = pageAuto

local pageAll = Instance.new("Frame")
pageAll.Size = UDim2.new(1, 0, 1, 0)
pageAll.BackgroundTransparency = 1
pageAll.Parent = content
pageAll.Visible = false

local pageCars = Instance.new("Frame")
pageCars.Size = UDim2.new(1, 0, 1, 0)
pageCars.BackgroundTransparency = 1
pageCars.Parent = content
pageCars.Visible = false

local pages = { pageAuto, pageAll, pageCars }
local tabNames = { "자동화", "전체 리모트", "차량" }
local tabButtons = {}

for i, name in ipairs(tabNames) do
    local tb = Instance.new("TextButton")
    tb.Size = UDim2.new(1 / #tabNames, -4, 1, 0)
    tb.BackgroundColor3 = Color3.fromRGB(40, 44, 60)
    tb.TextColor3 = Color3.fromRGB(220, 224, 235)
    tb.Font = Enum.Font.GothamMedium
    tb.TextSize = 13
    tb.Text = name
    tb.Parent = tabHolder
    corner(tb, 6)
    tabButtons[i] = tb
    tb.MouseButton1Click:Connect(function()
        for j, p in ipairs(pages) do
            p.Visible = (j == i)
            tabButtons[j].BackgroundColor3 = (j == i)
                and Color3.fromRGB(70, 90, 150)
                or Color3.fromRGB(40, 44, 60)
        end
    end)
end
tabButtons[1].BackgroundColor3 = Color3.fromRGB(70, 90, 150)

--==================== 상태 변수 ====================
local statusLabel
local statsLabel
local repeatCountBox
local allTitle
local carTitle
local promptEnabled = false
local spawnedCars = {}

--==================== 반복 횟수 ====================
repeatCountBox = Instance.new("TextBox")
repeatCountBox.Size = UDim2.new(1, -10, 0, 28)
repeatCountBox.BackgroundColor3 = Color3.fromRGB(36, 40, 56)
repeatCountBox.TextColor3 = Color3.fromRGB(240, 240, 245)
repeatCountBox.Font = Enum.Font.GothamMedium
repeatCountBox.TextSize = 13
repeatCountBox.Text = "10"
repeatCountBox.PlaceholderText = "반복 횟수 (기본 10)"
repeatCountBox.ClearTextOnFocus = false
repeatCountBox.LayoutOrder = 1
repeatCountBox.Parent = pageAuto
corner(repeatCountBox, 6)

local function repeatCount()
    local n = tonumber(repeatCountBox.Text or "") or 10
    if n < 1 then n = 1 end
    if n > 500 then n = 500 end
    return math.floor(n)
end

--==================== 잔액 표시 (leaderstats / Attribute / 폴더 자동 감지) ====================
local function getStatsText()
    local parts = {}

    local ls = LP:FindFirstChild("leaderstats")
    if ls then
        for _, v in ipairs(ls:GetChildren()) do
            if v:IsA("ValueBase") then
                table.insert(parts, v.Name .. ": " .. tostring(v.Value))
            end
        end
    end

    for k, v in pairs(LP:GetAttributes()) do
        if type(v) == "number" then
            table.insert(parts, "[Attr] " .. k .. ": " .. tostring(v))
        end
    end

    if #parts == 0 then
        for _, child in ipairs(LP:GetChildren()) do
            if child:IsA("Folder") or child:IsA("Configuration") then
                for _, v in ipairs(child:GetChildren()) do
                    if v:IsA("ValueBase") then
                        table.insert(parts,
                            child.Name .. "." .. v.Name .. ": " .. tostring(v.Value))
                    end
                end
            end
        end
    end

    if #parts == 0 then
        return "잔액 정보를 찾지 못함 (Attribute도 leaderstats도 없음)"
    end
    return table.concat(parts, "   |   ")
end

--==================== 리모트 발사 공용 ====================
local function fireRemote(remote, args, n, label)
    task.spawn(function()
        local okCount = 0
        for i = 1, n do
            if remote.Parent then
                local ok
                if remote:IsA("RemoteFunction") then
                    ok = pcall(function() remote:InvokeServer(unpackSafe(args)) end)
                else
                    ok = pcall(function() remote:FireServer(unpackSafe(args)) end)
                end
                if ok then okCount += 1 end
            end
            task.wait(0.05)
        end
        if statusLabel then
            statusLabel.Text = string.format(
                "%s x%d 발사 -> 성공 %d/%d\n잔액이 늘었는지 위의 잔액 표시를 확인하세요.",
                label or remote.Name, n, okCount, n
            )
        end
    end)
end

--==================== 전체 리모트 목록 (게임 전체 스캔) ====================
local function collectRemotes()
    local out, seen = {}, {}
    for _, d in ipairs(game:GetDescendants()) do
        local cn = d.ClassName
        if cn == "RemoteEvent" or cn == "RemoteFunction"
        or cn == "UnreliableRemoteEvent" then
            if not seen[d] then
                seen[d] = true
                table.insert(out, d)
            end
        end
    end
    return out
end

local moneyKeywords = {
    "cash", "money", "coin", "reward", "job", "complete", "finish",
    "pay", "payment", "claim", "deliver", "purchase", "buy", "earn", "payout"
}

local function isMoneyLikely(name)
    local lower = string.lower(name)
    for _, kw in ipairs(moneyKeywords) do
        if string.find(lower, kw, 1, true) then
            return true
        end
    end
    return false
end

local refreshRemotesBtn = Instance.new("TextButton")
refreshRemotesBtn.Size = UDim2.new(0, 110, 0, 22)
refreshRemotesBtn.Position = UDim2.new(1, -116, 0, 2)
refreshRemotesBtn.BackgroundColor3 = Color3.fromRGB(40, 60, 90)
refreshRemotesBtn.TextColor3 = Color3.fromRGB(238, 240, 245)
refreshRemotesBtn.Font = Enum.Font.GothamMedium
refreshRemotesBtn.TextSize = 12
refreshRemotesBtn.Text = "새로고침"
refreshRemotesBtn.Parent = pageAll
corner(refreshRemotesBtn, 6)

allTitle = Instance.new("TextLabel")
allTitle.Size = UDim2.new(1, -126, 0, 22)
allTitle.Position = UDim2.new(0, 6, 0, 2)
allTitle.BackgroundTransparency = 1
allTitle.Text = "리모트 목록 불러오는 중... (몇 초 걸릴 수 있음)"
allTitle.TextColor3 = Color3.fromRGB(200, 206, 220)
allTitle.Font = Enum.Font.Gotham
allTitle.TextSize = 12
allTitle.TextXAlignment = Enum.TextXAlignment.Left
allTitle.Parent = pageAll

local allList = makeList(pageAll, 30)

local function rebuildAllRemotes()
    refreshRemotesBtn.Text = "스캔 중..."
    task.spawn(function()
        local list = collectRemotes()
        for _, c in ipairs(allList:GetChildren()) do
            if c:IsA("TextButton") then c:Destroy() end
        end
        allTitle.Text = string.format(
            "전체 리모트 %d개 — 초록=돈 관련 가능성 높음 (클릭 시 반복 발사)",
            #list
        )
        for _, remote in ipairs(list) do
            local tag = remote:IsA("RemoteFunction") and "[RF] " or "[RE] "
            local path = remote:GetFullName()
            local color = isMoneyLikely(remote.Name)
                and Color3.fromRGB(40, 76, 52)
                or Color3.fromRGB(46, 48, 72)
            local btn = makeButton(tag .. remote.Name .. "  —  " .. path, allList, color)
            btn.TextXAlignment = Enum.TextXAlignment.Left
            btn.MouseButton1Click:Connect(function()
                fireRemote(remote, {}, repeatCount())
            end)
        end
        refreshRemotesBtn.Text = "새로고침"
        if statusLabel then
            statusLabel.Text = string.format("리모트 스캔 완료: %d개 발견", #list)
        end
    end)
end

refreshRemotesBtn.MouseButton1Click:Connect(rebuildAllRemotes)

--==================== 차량 스캔/소환 ====================
local function findCarModels()
    local seen, out = {}, {}
    local function scan(root, src)
        for _, d in ipairs(root:GetDescendants()) do
            if d:IsA("Model") and d ~= LP.Character and not seen[d] then
                local seat = d:FindFirstChildWhichIsA("VehicleSeat", true)
                if seat and #d:GetChildren() < 40 then
                    seen[d] = true
                    table.insert(out, { model = d, source = src })
                end
            end
        end
    end
    scan(ReplicatedStorage, "RS")
    scan(Workspace, "WS")
    return out
end

local function spawnCar(model)
    local char = LP.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then
        if statusLabel then statusLabel.Text = "캐릭터가 없어 소환 실패" end
        return
    end
    local ok, clone = pcall(function() return model:Clone() end)
    if not ok or not clone then
        if statusLabel then
            statusLabel.Text = "차량 복제 실패 (차단된 모델일 수 있음): " .. model.Name
        end
        return
    end
    local cf = hrp.CFrame * CFrame.new(0, 3, -15)
    clone.Parent = Workspace
    pcall(function() clone:PivotTo(cf) end)
    pcall(function()
        for _, p in ipairs(clone:GetDescendants()) do
            if p:IsA("BasePart") then
                p.Anchored = false
                pcall(function() p:SetNetworkOwner(LP) end)
            end
        end
    end)
    table.insert(spawnedCars, clone)
    if statusLabel then
        statusLabel.Text = "차량 소환 완료: " .. model.Name .. " (클라이언트 전용, 타인에게는 안 보임)"
    end
end

local refreshCarsBtn = Instance.new("TextButton")
refreshCarsBtn.Size = UDim2.new(0.5, -8, 0, 28)
refreshCarsBtn.Position = UDim2.new(0, 4, 0, 2)
refreshCarsBtn.BackgroundColor3 = Color3.fromRGB(40, 60, 90)
refreshCarsBtn.TextColor3 = Color3.fromRGB(238, 240, 245)
refreshCarsBtn.Font = Enum.Font.GothamMedium
refreshCarsBtn.TextSize = 13
refreshCarsBtn.Text = "차량 모델 새로고침"
refreshCarsBtn.Parent = pageCars
corner(refreshCarsBtn, 6)

local clearCarsBtn = Instance.new("TextButton")
clearCarsBtn.Size = UDim2.new(0.5, -8, 0, 28)
clearCarsBtn.Position = UDim2.new(0.5, 4, 0, 2)
clearCarsBtn.BackgroundColor3 = Color3.fromRGB(80, 46, 46)
clearCarsBtn.TextColor3 = Color3.fromRGB(238, 240, 245)
clearCarsBtn.Font = Enum.Font.GothamMedium
clearCarsBtn.TextSize = 13
clearCarsBtn.Text = "소환 차량 제거"
clearCarsBtn.Parent = pageCars
corner(clearCarsBtn, 6)

carTitle = Instance.new("TextLabel")
carTitle.Size = UDim2.new(1, -12, 0, 20)
carTitle.Position = UDim2.new(0, 6, 0, 34)
carTitle.BackgroundTransparency = 1
carTitle.Text = "차량 스캔 전"
carTitle.TextColor3 = Color3.fromRGB(200, 206, 220)
carTitle.Font = Enum.Font.Gotham
carTitle.TextSize = 12
carTitle.TextXAlignment = Enum.TextXAlignment.Left
carTitle.Parent = pageCars

local carsList = makeList(pageCars, 58)

local function rebuildCars()
    for _, c in ipairs(carsList:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    local cars = findCarModels()
    carTitle.Text = string.format("차량 모델 %d개 (클릭하면 내 앞에 소환)", #cars)
    for _, info in ipairs(cars) do
        local btn = makeButton(
            info.source .. " | " .. info.model.Name,
            carsList,
            Color3.fromRGB(60, 46, 74)
        )
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.MouseButton1Click:Connect(function()
            spawnCar(info.model)
        end)
    end
end

refreshCarsBtn.MouseButton1Click:Connect(rebuildCars)

clearCarsBtn.MouseButton1Click:Connect(function()
    for _, m in ipairs(spawnedCars) do
        if m and m.Parent then m:Destroy() end
    end
    tableClear(spawnedCars)
    if statusLabel then statusLabel.Text = "소환 차량 제거 완료" end
end)

--==================== 자동화 페이지 ====================
statsLabel = Instance.new("TextLabel")
statsLabel.Size = UDim2.new(1, -10, 0, 40)
statsLabel.BackgroundColor3 = Color3.fromRGB(30, 34, 48)
statsLabel.TextColor3 = Color3.fromRGB(240, 240, 245)
statsLabel.Font = Enum.Font.Gotham
statsLabel.TextSize = 12
statsLabel.TextWrapped = true
statsLabel.TextXAlignment = Enum.TextXAlignment.Left
statsLabel.Text = "잔액: ..."
statsLabel.LayoutOrder = 2
statsLabel.Parent = pageAuto
corner(statsLabel, 6)

local promptBtn = makeButton("ProximityPrompt 자동클릭: OFF", pageAuto,
    Color3.fromRGB(60, 60, 80))
promptBtn.LayoutOrder = 3
promptBtn.MouseButton1Click:Connect(function()
    promptEnabled = not promptEnabled
    promptBtn.Text = "ProximityPrompt 자동클릭: "
        .. (promptEnabled and "ON" or "OFF")
    promptBtn.BackgroundColor3 = promptEnabled
        and Color3.fromRGB(70, 90, 150) or Color3.fromRGB(60, 60, 80)
    if statusLabel then
        statusLabel.Text = promptEnabled
            and "자동클릭 ON: 직업 완료 지점(피자 가게, 승객 탑승지 등) 근처에 서 있으면 자동으로 상호작용합니다."
            or "자동클릭 OFF"
    end
end)

local fireAllBtn = makeButton("모든 리모트 0인자 발사 (위험)", pageAuto,
    Color3.fromRGB(90, 60, 50))
fireAllBtn.LayoutOrder = 4
fireAllBtn.MouseButton1Click:Connect(function()
    local list = collectRemotes()
    local n = repeatCount()
    if statusLabel then
        statusLabel.Text = string.format("전체 리모트 %d개 x%d 발사 중...", #list, n)
    end
    task.spawn(function()
        local okCount, tryCount = 0, 0
        for _, remote in ipairs(list) do
            for i = 1, n do
                if remote.Parent then
                    tryCount += 1
                    local ok
                    if remote:IsA("RemoteFunction") then
                        ok = pcall(function() remote:InvokeServer() end)
                    else
                        ok = pcall(function() remote:FireServer() end)
                    end
                    if ok then okCount += 1 end
                end
                task.wait(0.03)
            end
        end
        if statusLabel then
            statusLabel.Text = string.format(
                "전체 발사 완료: 성공 %d/%d\nReset/Sell류가 포함되므로 차량이 사라질 수 있습니다.",
                okCount, tryCount
            )
        end
    end)
end)

statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -10, 0, 110)
statusLabel.BackgroundColor3 = Color3.fromRGB(28, 30, 40)
statusLabel.TextColor3 = Color3.fromRGB(200, 206, 220)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 12
statusLabel.TextWrapped = true
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.TextYAlignment = Enum.TextYAlignment.Top
statusLabel.Text = "준비 완료."
statusLabel.LayoutOrder = 5
statusLabel.Parent = pageAuto
corner(statusLabel, 6)

--==================== ProximityPrompt 자동 클릭 루프 ====================
local function firePrompt(p)
    if type(fireproximityprompt) == "function" then
        pcall(fireproximityprompt, p)
    else
        pcall(function()
            p:InputHoldBegin()
            task.wait(p.HoldDuration or 0)
            p:InputHoldEnd()
        end)
    end
end

task.spawn(function()
    while gui.Parent do
        task.wait(0.35)
        if promptEnabled then
            local char = LP.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            if hrp then
                for _, d in ipairs(Workspace:GetDescendants()) do
                    if d:IsA("ProximityPrompt") and d.Enabled then
                        local pos
                        local parent = d.Parent
                        if parent:IsA("BasePart") then
                            pos = parent.Position
                        elseif parent:IsA("Attachment") then
                            pos = parent.WorldPosition
                        elseif parent:IsA("Model") and parent.PrimaryPart then
                            pos = parent.PrimaryPart.Position
                        end
                        if pos and (pos - hrp.Position).Magnitude < (d.MaxActivationDistance or 10) then
                            firePrompt(d)
                        end
                    end
                end
            end
        end
    end
end)

--==================== 초기화 ====================
rebuildAllRemotes()
rebuildCars()

task.spawn(function()
    while gui.Parent do
        task.wait(1)
        pcall(function()
            statsLabel.Text = "잔액: " .. getStatsText()
        end)
    end
end)

statusLabel.Text = ("v4 실행 완료 (후킹 불가 모드 — 정상)\n\n"
    .. "돈 버리는 순서:\n"
    .. "1) '전체 리모트' 탭에서 초록색 리모트 클릭 -> 반복 발사\n"
    .. "2) 자동화 탭의 잔액 표시로 변화 확인, 없으면 다음 후보 클릭\n"
    .. "3) 안 되면 ProximityPrompt 자동클릭 ON 후 실제 직업 완료 반복\n"
    .. "4) '차량' 탭에서 모델 클릭 -> 내 앞에 소환 (클라이언트 전용)")

print("[DriveTestHelper] v4 loaded.")

end -- main

--==================== 전체 실행 + 오류 줄번호 추적 ====================
xpcall(main, function(err)
    warn("[DriveTestHelper] 오류 발생: " .. tostring(err))
    warn(debug.traceback(err))
end)
