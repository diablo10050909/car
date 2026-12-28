local TweenService = game:GetService("TweenService")
local function tweenTo(cframe)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local dist = (hrp.Position - cframe.Position).Magnitude
    local time = dist / CONFIG.TweenSpeed
    local tw = TweenService:Create(hrp, TweenInfo.new(time, Enum.EasingStyle.Linear), {CFrame = cframe})
    tw:Play()
    tw.Completed:Wait()
end
