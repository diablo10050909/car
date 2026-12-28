--[[ ============================================================
     Can You Pass A Driving Test - 통합 리컨 덤프 v2 (풀버전)
     저사양 실행기 호환: 훅/metatable 함수 미사용
     기능:
       [1] 전체 Remote 덤프 (위치 + 부모 구조)
       [2] 퀘스트/시험/차량 관련 오브젝트 스캔
       [3] ProximityPrompt 덤프 (NPC 상호작용 E키)
       [4] leaderstats / 플레이어 데이터 덤프
       [5] PlayerGui 구조 + 클릭 가능한 버튼 후보 나열
       [6] workspace 내 시험/차량 관련 모델 & 좌표 수집
       [7] ClickDetector / TouchTransmitter 덤프
       [8] GUI 버튼 자동 클릭 테스트 함수 제공 (수동 실행용)
     ============================================================ ]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")

local KEYWORDS = {
    "quest", "job", "test", "drive", "license", "claim",
    "reward", "car", "vehicle", "nitro", "tuning", "book",
    "exam", "traffic", "road", "sign", "start", "finish",
    "checkpoint", "money", "cash", "buy", "shop", "dealer",
    "spawn", "npc", "instructor", "teacher"
}

local totalRemotes = 0
local totalObjects = 0
local totalPrompts = 0
local totalButtons = 0
local totalClicks = 0

------------------------------------------------------------
-- [1] 전체 Remote 덤프
------------------------------------------------------------
print("========== [1] 전체 Remote 덤프 ==========")
for _, v in pairs(game:GetDescendants()) do
    local ok = pcall(function()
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
local function scanObject(v)
    local n = string.lower(v.Name)
    for _, kw in ipairs(KEYWORDS) do
        if string.find(n, kw, 1, true) then
            totalObjects = totalObjects + 1
            local posStr = ""
            pcall(function()
                if v:IsA("BasePart") or v:IsA("Model") then
                    if v:IsA("Model") then
                        local pp = v.PrimaryPart
                        if pp then posStr = " | pos: " .. tostring(pp.Position) end
                    else
                        posStr = " | pos: " .. tostring(v.Position)
                    end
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
-- [3] ProximityPrompt 덤프 (NPC 근처 E키 상호작용)
------------------------------------------------------------
print("========== [3] ProximityPrompt 덤프 ==========")
for _, v in pairs(workspace:GetDescendants()) do
    pcall(function()
        if v:IsA("ProximityPrompt") then
            totalPrompts = totalPrompts + 1
            local parentPath = "nil"
            pcall(function() parentPath = v.Parent:GetFullName() end)
            print("[PROMPT] " .. parentPath)
            print("         ActionText: " .. tostring(v.ActionText) .. " | ObjectText: " .. tostring(v.ObjectText))
            print("         KeyboardKeyCode: " .. tostring(v.KeyboardKeyCode) .. " | HoldDuration: " .. tostring(v.HoldDuration))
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
            if v:IsA("IntValue") or v:IsA("NumberValue") or v:IsA("StringValue") or v:IsA("BoolValue") then
                val = tostring(v.Value)
            end
        end)
        print("[STAT] " .. v.Name .. " (" .. v.ClassName .. ") = " .. val)
    end
else
    print("[STAT] leaderstats 없음")
end
-- 값 오브젝트 전체 스캔 (Values inside LocalPlayer/workspace)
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
-- [6] 시험/차량 모델 좌표 수집 (자동 이동 목적지 후보)
------------------------------------------------------------
print("========== [6] 목적지 좌표 후보 ==========")
for _, v in pairs(workspace:GetDescendants()) do
    pcall(function()
        if v:IsA("Model") and v.PrimaryPart then
            local n = string.lower(v.Name)
            for _, kw in ipairs({"test", "exam", "license", "start", "checkpoint", "finish"}) do
                if string.find(n, kw, 1, true) then
                    print("[DEST] " .. v:GetFullName() .. " | pos: " .. tostring(v.PrimaryPart.Position))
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
-- [8] GUI 버튼 자동 클릭 함수 (필요할 때 수동 호출)
-- 사용법: _G.ClickButton("버튼이름")  또는  _G.ClickButton(번호)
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
                    -- signals 백업
                    pcall(function()
                        firesignal(v.Activated)
                    end)
                    -- 최후: 물리 클릭 시뮬레이션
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
-- 요약
------------------------------------------------------------
print("==========================================")
print("요약: Remote=" .. totalRemotes
    .. " 키워드OBJ=" .. totalObjects
    .. " Prompt=" .. totalPrompts
    .. " 버튼=" .. totalButtons
    .. " 클릭인터랙션=" .. totalClicks)
print("덤프 완료. 출력 전체를 복사해서 보내줘.")
print("버튼 자동클릭 테스트: _G.ClickButton(\"퀘스트버튼이름\") 또는 _G.ClickButton(번호)")
print("==========================================")
