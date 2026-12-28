--[[ Can You Pass A Driving Test - 구조 덤프 올인원 v1 ]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")

print("========== [1] 전체 Remote 덤프 ==========")
for _, v in ipairs(game:GetDescendants()) do
    if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") or v:IsA("UnreliableRemoteEvent") then
        print("[RMT]", v.ClassName, v:GetFullName())
    end
end

print("========== [2] 퀘스트/시험 관련 오브젝트 ==========")
local keywords = {"quest", "job", "test", "drive", "license", "claim", "reward", "car", "nitro", "tuning"}
local function scan(root)
    for _, v in ipairs(root:GetDescendants()) do
        local n = string.lower(v.Name)
        for _, kw in ipairs(keywords) do
            if string.find(n, kw, 1, true) then
                print("[OBJ]", v.ClassName, v:GetFullName())
                break
            end
        end
    end
end
scan(workspace)
scan(RS)

print("========== [3] PlayerGui 구조 (5단계) ==========")
local function walk(parent, depth)
    if depth > 5 then return end
    for _, v in ipairs(parent:GetChildren()) do
        print(string.rep("  ", depth) .. v.Name .. " (" .. v.ClassName .. ")")
        walk(v, depth + 1)
    end
end
walk(pg, 0)

print("========== [4] FireServer 훅 설치 ==========")
if not _G.__rmt_hook then
    _G.__rmt_hook = true
    local mt = getrawmetatable(game)
    local oldNC = mt.__namecall
    setreadonly(mt, false)
    mt.__namecall = newcclosure(function(self, ...)
        local m = getnamecallmethod()
        if m == "FireServer" or m == "InvokeServer" then
            local args = {...}
            local s = ""
            for i, a in ipairs(args) do
                local t = typeof(a) == "table" and "{table}" or tostring(a)
                s = s .. t .. (i < #args and ", " or "")
            end
            print("[FIRE]", m, tostring(self:GetFullName()), "args:", s)
        end
        return oldNC(self, ...)
    end)
    setreadonly(mt, true)
    print(">>> 훅 완료! 이제 게임에서:")
    print(">>>  1) 퀘스트 수락 버튼 1회 클릭")
    print(">>>  2) 운전시험 예약(Book Test) 버튼 1회 클릭")
    print(">>>  그 뒤 [FIRE] 라인들을 전부 복사해서 보내줘")
else
    print(">>> 이미 훅이 걸려 있음. 바로 버튼 눌러봐.")
end

print("========== 덤프 끝. 출력 전체 복사 ==========")
