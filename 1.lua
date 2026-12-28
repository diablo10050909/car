-- Can You Pass A Driving Test - AutoQuest v0.1
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local running = false

-- [수정 필요] 리모트 스파이 결과로 교체
local QuestRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("AcceptQuest", 10)
local CompleteRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("FinishQuest", 10)

-- 설정
local CONFIG = {
    JobsToAccept = "All",   -- 특정 퀘스트만 받으려면 {"Quest1","Quest2"}
    TweenSpeed = 100,       -- 낮을수록 안전 (20~50 권장)
    LoopDelay = 0.5,
}

local function acceptQuest(id)
    if QuestRemote then
        QuestRemote:FireServer(id)
    end
end

local function completeQuest(id)
    if CompleteRemote then
        CompleteRemote:FireServer(id)
    end
end

-- 퀘스트 감지: 서버가 주는 퀘스트 목록 구조도 스파이 후 맞춰야 함
local function getAvailableQuests()
    local quests = {}
    local questFolder = workspace:FindFirstChild("Quests") 
        or workspace:FindFirstChild("Jobs")
    if questFolder then
        for _, q in pairs(questFolder:GetChildren()) do
            table.insert(quests, q.Name)
        end
    end
    return quests
end

-- 메인 루프
local function autoQuestLoop()
    while running do
        local quests = getAvailableQuests()
        for _, id in ipairs(quests) do
            if not running then break end
            if CONFIG.JobsToAccept == "All" 
               or table.find(CONFIG.JobsToAccept, id) then
                acceptQuest(id)
                task.wait(1)
                completeQuest(id)
            end
            task.wait(CONFIG.LoopDelay)
        end
        task.wait(1)
    end
end

-- GUI 토글 연결 (기존 GUI 쓰면 이 부분만 붙여줘)
_G.ToggleAutoQuest = function(state)
    running = state
    if state then
        task.spawn(autoQuestLoop)
    end
end
