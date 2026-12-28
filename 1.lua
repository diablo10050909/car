-- 전체 Remote 덤프
for _, v in ipairs(game:GetDescendants()) do
    if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") 
       or v:IsA("UnreliableRemoteEvent") then
        print("[RMT]", v.ClassName, v:GetFullName())
    end
end
print("=== 덤프 완료 ===")
