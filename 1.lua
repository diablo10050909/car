--[[ ============================================================
     Can You Pass A Driving Test - 통합 리컨 덤프 v3.1 (localhost HTTP)
     저사양 실행기 호환: 훅/metatable 함수 미사용
     기능:
       [0] print 후킹 → 로그 버퍼 수집
       [1] 전체 Remote 덤프
       [2] 퀘스트/시험/차량 관련 오브젝트 스캔
       [3] ProximityPrompt 덤프
       [4] leaderstats / 플레이어 데이터 덤프
       [5] PlayerGui 구조 + 버튼 후보
       [6] 시험/차량 모델 좌표 수집
       [7] ClickDetector / TouchTransmitter 덤프
       [8] GUI 버튼 자동 클릭 함수
       [9] LogService + print 버퍼 → HTTP POST 전송 (localhost)
     ============================================================ ]]

------------------------------------------------------------
-- ★★★ 여기만 수정하세요 ★★★
------------------------------------------------------------
local WEBHOOK_URL = "http://localhost:3000/log"
-- 127.0.0.1 대신 반드시 localhost 사용 (Roblox가 리터럴 사설 IP 차단)
-- 다른 기기/서버면 "http://192.168.0.10:3000/log" 처럼 IP 변경

------------------------------------------------------------
-- [0] 로그 수집 인프라
------------------------------------------------------------
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local LogService = game:GetService("LogService")

local LocalPlayer = Players.LocalPlayer
local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")

local originalPrint = print
local logBuffer = {}

local function hookedPrint(...)
    local args = {...}
    local parts = {}
    for i = 1, #args do
        parts[i] = tostring(args[i])
    end
    local line = table.concat(parts, " ")
    logBuffer[#logBuffer + 1] = line
    originalPrint(unpack(args))
end

print = hookedPrint

------------------------------------------------------------
-- [1] 전체 Remote 덤프
------------------------------------------------------------
print("========== [1] 전체 Remote 덤프 ==========")
local totalRemotes = 0
for _, v in pairs(game:GetDescendants()) do
    pcall(function()
        if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
            totalRemotes = totalRemotes + 1
            local parentName = "nil"
            pcall(function() parentName = v.Parent.Name end)
            print("[RMT] " .. v.ClassName .. " | " .. v:GetFullName())
            print("      부모: " .. parentName .. " | 자식 수: " .. tostring(#v:GetChildren()))
        end
    end)
end
print("[1] 총 Remote 수: " .. totalRemotes)

------------------------------------------------------------
-- [2] 키워드 오브젝트 스캔
------------------------------------------------------------
print("========== [2] 키워드 오브젝트 스캔 ==========")
local KEYWORDS = {
    "quest", "job", "test", "drive", "license", "claim",
    "reward", "car", "vehicle", "nitro", "tuning", "book",
    "exam", "traffic", "road", "sign", "start", "finish",
    "checkpoint", "money", "cash", "buy", "shop", "dealer",
    "spawn", "npc", "instructor", "teacher"
}
local totalObjects = 0

local function scanObject(v)
    local n = string.lower(v.Name)
    for _, kw in ipairs(KEYWORDS) do
        if string.find(n, kw, 1, true) then
            totalObjects = totalObjects + 1
            local posStr = ""
            pcall(function()
                if v:IsA("Model") then
                    local pp = v.PrimaryPart
                    if pp then posStr = " | pos: " .. tostring(pp.Position) end
                elseif v:IsA("BasePart") then
                    posStr = " | pos: " .. tostring(v.Position)
                end
            end)
            print("[OBJ] " .. v.ClassName .. " | " .. v:GetFullName() .. posStr)
            break
        end
    end
end

local function scanRoot(root)
    pcall(function()
        for _, v in pairs(root:GetDescendants()) do
            scanObject(v)
        end
    end)
end

scanRoot(workspace)
scanRoot(RS)
print("[2] 총 키워드 오브젝트: " .. totalObjects)

------------------------------------------------------------
-- [3] ProximityPrompt 덤프
------------------------------------------------------------
print("========== [3] ProximityPrompt 덤프 ==========")
local totalPrompts = 0
for _, v in pairs(workspace:GetDescendants()) do
    pcall(function()
        if v:IsA("ProximityPrompt") then
            totalPrompts = totalPrompts + 1
            local parentPath = "nil"
            pcall(function() parentPath = v.Parent:GetFullName() end)
            print("[PROMPT] " .. parentPath)
            print("         ActionText: " .. tostring(v.ActionText)
                .. " | ObjectText: " .. tostring(v.ObjectText))
            print("         KeyboardKeyCode: " .. tostring(v.KeyboardKeyCode)
                .. " | HoldDuration: " .. tostring(v.HoldDuration))
        end
    end)
end
print("[3] 총 ProximityPrompt: " .. totalPrompts)

------------------------------------------------------------
-- [4] leaderstats / 플레이어 데이터 덤프
------------------------------------------------------------
print("========== [4] 플레이어 데이터 덤프 ==========")
local char = LocalPlayer.Character
if char then
    print("[CHAR] " .. char.Name)
    for _, v in pairs(char:GetChildren()) do
        print("  - " .. v.Name .. " (" .. v.ClassName .. ")")
    end
end

local stats = LocalPlayer:FindFirstChild("leaderstats")
if stats then
    for _, v in pairs(stats:GetChildren()) do
        local val = "?"
        pcall(function()
            if v:IsA("ValueBase") then
                val = tostring(v.Value)
            end
        end)
        print("[STAT] " .. v.Name .. " (" .. v.ClassName .. ") = " .. val)
    end
else
    print("[STAT] leaderstats 없음")
end

for _, v in pairs(LocalPlayer:GetDescendants()) do
    pcall(function()
        if v:IsA("ValueBase") then
            local val = "?"
            pcall(function() val = tostring(v.Value) end)
            print("[VAL] " .. v:GetFullName() .. " (" .. v.ClassName .. ") = " .. val)
        end
    end)
end

------------------------------------------------------------
-- [5] PlayerGui 구조 + 버튼 후보
------------------------------------------------------------
print("========== [5] PlayerGui 구조 ==========")
local totalButtons = 0
if pg then
    local function walk(parent, depth)
        if depth > 4 then return end
        for _, v in pairs(parent:GetChildren()) do
            local extra = ""
            pcall(function()
                if v:IsA("TextButton") or v:IsA("ImageButton") then
                    totalButtons = totalButtons + 1
                    extra = "  <<< [버튼후보 #" .. totalButtons .. "]"
                end
            end)
            print(string.rep("  ", depth) .. v.Name .. " (" .. v.ClassName .. ")" .. extra)
            pcall(walk, v, depth + 1)
        end
    end
    pcall(walk, pg, 0)
    print("[5] 총 버튼 후보: " .. totalButtons)
else
    print("[5] PlayerGui 없음")
end

------------------------------------------------------------
-- [6] 시험/차량 모델 좌표 수집
------------------------------------------------------------
print("========== [6] 목적지 좌표 후보 ==========")
for _, v in pairs(workspace:GetDescendants()) do
    pcall(function()
        if v:IsA("Model") and v.PrimaryPart then
            local n = string.lower(v.Name)
            for _, kw in ipairs({"test", "exam", "license", "start", "checkpoint", "finish"}) do
                if string.find(n, kw, 1, true) then
                    print("[DEST] " .. v:GetFullName()
                        .. " | pos: " .. tostring(v.PrimaryPart.Position))
                    break
                end
            end
        end
    end)
end

------------------------------------------------------------
-- [7] ClickDetector / TouchTransmitter 덤프
------------------------------------------------------------
print("========== [7] 클릭/터치 인터랙션 덤프 ==========")
local totalClicks = 0
for _, v in pairs(workspace:GetDescendants()) do
    pcall(function()
        if v:IsA("ClickDetector") or v:IsA("TouchTransmitter") then
            totalClicks = totalClicks + 1
            print("[CLICK] " .. v.ClassName .. " | " .. v.Parent:GetFullName())
        end
    end)
end
print("[7] 총 클릭 인터랙션: " .. totalClicks)

------------------------------------------------------------
-- [8] GUI 버튼 자동 클릭 함수
------------------------------------------------------------
_G.ClickButton = function(query)
    if not pg then return print("PlayerGui 없음") end
    local num = tonumber(query)
    local idx = 0
    for _, v in pairs(pg:GetDescendants()) do
        pcall(function()
            if v:IsA("TextButton") or v:IsA("ImageButton") then
                idx = idx + 1
                local matched = false
                if num then
                    matched = (idx == num)
                else
                    local n = string.lower(v.Name)
                    local q = string.lower(tostring(query))
                    matched = string.find(n, q, 1, true) ~= nil
                end
                if matched then
                    print("[CLICK] 클릭 시도: " .. v:GetFullName())
                    for _, conn in pairs(getconnections and getconnections(v.Activated) or {}) do
                        pcall(function() conn:Fire() end)
                    end
                    pcall(function() firesignal(v.Activated) end)
                    pcall(function()
                        local pos = v.AbsolutePosition + v.AbsoluteSize / 2
                        local VIM = game:GetService("VirtualInputManager")
                        VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
                        VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
                    end)
                end
            end
        end)
    end
end

------------------------------------------------------------
-- [9] HTTP로 로그 전송 (localhost)
------------------------------------------------------------
print("========== [9] HTTP 전송 ==========")

local function sendLogToWeb()
    -- 1) LogService 히스토리
    local lines = {}
    local ok, history = pcall(function()
        return LogService:GetLogHistory()
    end)
    if ok and history then
        for _, entry in ipairs(history) do
            lines[#lines + 1] = entry.message
        end
    end

    -- 2) print 후킹 버퍼 합치기 (중복 제거)
    local seen = {}
    for _, l in ipairs(lines) do seen[l] = true end
    if _G._LogBuffer then
        for _, l in ipairs(_G._LogBuffer) do
            if not seen[l] then
                lines[#lines + 1] = l
                seen[l] = true
            end
        end
    end

    local payload = table.concat(lines, "\n")

    -- 3) JSON 본문
    local body = HttpService:JSONEncode({
        timestamp = os.date("%Y-%m-%d %H:%M:%S"),
        player    = LocalPlayer.Name,
        log       = payload,
    })

    -- 4) POST
    local success, err = pcall(function()
        HttpService:PostAsync(
            WEBHOOK_URL,
            body,
            Enum.HttpContentType.ApplicationJson
        )
    end)

    if success then
        originalPrint("[HTTP] 전송 성공 (" .. #payload .. " bytes) → " .. WEBHOOK_URL)
    else
        originalPrint("[HTTP] 전송 실패: " .. tostring(err))
        originalPrint("[HTTP] URL 확인: " .. WEBHOOK_URL)
    end
end

-- 전역 보관
_G._LogBuffer = logBuffer
_G.SendLogToWeb = sendLogToWeb

------------------------------------------------------------
-- 요약
------------------------------------------------------------
print("==========================================")
print("요약: Remote=" .. totalRemotes
    .. " 키워드OBJ=" .. totalObjects
    .. " Prompt=" .. totalPrompts
    .. " 버튼=" .. totalButtons
    .. " 클릭인터랙션=" .. totalClicks)
print("버튼 자동클릭: _G.ClickButton(\"이름\") 또는 _G.ClickButton(번호)")
print("로그 재전송: _G.SendLogToWeb()")
print("==========================================")

------------------------------------------------------------
-- 자동 전송 실행
------------------------------------------------------------
sendLogToWeb()
