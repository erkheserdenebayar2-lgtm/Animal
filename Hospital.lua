-- Animal Hospital Item Giver v2 (Delta Executor)
-- Run this, then use the GUI. Check output for debug info.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")
local player = Players.LocalPlayer

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "AH_ItemGiver"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 420, 0, 550)
frame.Position = UDim2.new(0.5, -210, 0.5, -275)
frame.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 50)
title.BackgroundColor3 = Color3.fromRGB(45, 45, 65)
title.Text = "Animal Hospital Item Giver v2"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Parent = frame

local scrolling = Instance.new("ScrollingFrame")
scrolling.Size = UDim2.new(1, -20, 1, -120)
scrolling.Position = UDim2.new(0, 10, 0, 60)
scrolling.BackgroundTransparency = 1
scrolling.ScrollBarThickness = 10
scrolling.Parent = frame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 6)
listLayout.Parent = scrolling

local itemsList = {
    "Gun", "Taser", "FireExtinguisher", "Coffee", "ChocolateBar", 
    "RunFastCola", "TeddyBear", "Scanner", "DeployableCamera",
    "Medkit", "Bandages", "MintTea", "Antibiotics"
}

local function tryGiveItem(itemName)
    print("=== Trying to give: " .. itemName .. " ===")
    
    -- Method 1: Clone from ReplicatedStorage / StarterPack
    local found = false
    for _, container in pairs({ReplicatedStorage, StarterPack, ReplicatedStorage:FindFirstChild("Tools"), ReplicatedStorage:FindFirstChild("Items")}) do
        if container then
            local tool = container:FindFirstChild(itemName) or container:FindFirstChild(itemName .. "Tool")
            if tool then
                local clone = tool:Clone()
                clone.Parent = player.Backpack
                print("✓ Cloned from " .. container.Name)
                found = true
                break
            end
        end
    end
    
    -- Method 2: Fire common remotes
    if not found then
        local remotes = {
            ReplicatedStorage:FindFirstChild("GiveItem"),
            ReplicatedStorage:FindFirstChild("PurchaseTool"),
            ReplicatedStorage.Remotes:FindFirstChild("BuyItem") or ReplicatedStorage:FindFirstChild("BuyItem"),
            ReplicatedStorage:FindFirstChild("GiveTool")
        }
        for _, remote in ipairs(remotes) do
            if remote and (remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction")) then
                pcall(function()
                    remote:FireServer(itemName)
                    print("✓ Fired remote: " .. remote:GetFullName())
                end)
                found = true
            end
        end
    end
    
    if not found then
        warn("✗ No method found for " .. itemName .. ". Use a remote spy!")
    end
end

-- Create buttons
for _, item in ipairs(itemsList) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 45)
    btn.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    btn.Text = "Get " .. item
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextScaled = true
    btn.Parent = scrolling
    
    btn.MouseButton1Click:Connect(function()
        tryGiveItem(item)
    end)
end

scrolling.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 50)

-- Extra buttons
local giveAllBtn = Instance.new("TextButton")
giveAllBtn.Size = UDim2.new(0.48, 0, 0, 40)
giveAllBtn.Position = UDim2.new(0.02, 0, 1, -55)
giveAllBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
giveAllBtn.Text = "Give ALL Items"
giveAllBtn.TextColor3 = Color3.new(1,1,1)
giveAllBtn.Parent = frame
giveAllBtn.MouseButton1Click:Connect(function()
    for _, item in ipairs(itemsList) do
        task.wait(0.3)
        tryGiveItem(item)
    end
end)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0.48, 0, 0, 40)
closeBtn.Position = UDim2.new(0.52, 0, 1, -55)
closeBtn.BackgroundColor3 = Color3.fromRGB(170, 0, 0)
closeBtn.Text = "Close GUI"
closeBtn.TextColor3 = Color3.new(1,1,1)
closeBtn.Parent = frame
closeBtn.MouseButton1Click:Connect(function()
    screenGui:Destroy()
end)

print("✅ GUI Loaded! Open F9 / Output window to see debug messages.")
print("Tip: Use Delta's Remote Spy while clicking buttons to find real remotes.")
