local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AnticheatConfig = require(ReplicatedStorage.Shared.AnticheatConfig)

local player = Players.LocalPlayer
local anticheatEvent = ReplicatedStorage:WaitForChild("AnticheatEvent")

local function checkGuis()
    local playerGui = player:WaitForChild("PlayerGui")
    
    for _, gui in ipairs(playerGui:GetChildren()) do
        if gui:IsA("ScreenGui") then
            local isAllowed = false
            for _, allowedName in ipairs(AnticheatConfig.AllowedGuis) do
                if gui.Name == allowedName then
                    isAllowed = true
                    break
                end
            end
            
            if not isAllowed then
                -- Double check potentially hidden/randomized names if needed
                -- For now, strict whitelist
                anticheatEvent:FireServer("Illegal GUI", "Found GUI: " .. gui.Name)
            end
        end
    end
end

-- Run check periodically
task.spawn(function()
    while true do
        task.wait(AnticheatConfig.HeartbeatInterval)
        anticheatEvent:FireServer("Heartbeat", "Ping")
    end
end)

while true do
    task.wait(5)
    pcall(checkGuis)
end
