for _, v in pairs(game:GetDescendants()) do
    if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
        local name = string.lower(v.Name)
        if string.find(name, "quest") or string.find(name, "job") 
           or string.find(name, "test") or string.find(name, "drive") then
            print(v:GetFullName())
        end
    end
end
