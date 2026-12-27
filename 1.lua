local names = {
    "table.unpack", "unpack", "newcclosure", "setreadonly",
    "getrawmetatable", "getnamecallmethod", "hookmetamethod",
    "table.clear", "task.spawn", "task.wait", "fireproximityprompt",
    "getgenv", "debug.traceback", "math.floor"
}

print("===== 실행기 함수 진단 =====")
for _, path in ipairs(names) do
    local ok, val = pcall(loadstring("return " .. path))
    local status
    if not ok then
        status = "파싱 실패 (존재 X)"
    elseif type(val) == "function" then
        status = "OK (function)"
    elseif val == nil then
        status = "nil!!"
    else
        status = tostring(type(val))
    end
    print(string.format("%-24s : %s", path, status))
end
print("PlaceId: " .. tostring(game.PlaceId))
print("===== 진단 끝 =====")
