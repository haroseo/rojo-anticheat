local Players = game:GetService("Players")
local AnticheatConfig = require(game:GetService("ReplicatedStorage").Shared.AnticheatConfig)

local CrowdCheck = {}
CrowdCheck.__index = CrowdCheck

function CrowdCheck.new(player)
    local self = setmetatable({}, CrowdCheck)
    self.Player = player
    self.LastCheckTime = 0
    return self
end

function CrowdCheck:Update(deltaTime)
    local now = os.clock()
    if now - self.LastCheckTime < 1 then return false end -- Check once per second to save performance
    self.LastCheckTime = now

    local character = self.Player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    local myPosition = character.HumanoidRootPart.Position
    local count = 0
    
    for _, otherPlayer in ipairs(Players:GetPlayers()) do
        if otherPlayer ~= self.Player and otherPlayer.Character and otherPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local otherPos = otherPlayer.Character.HumanoidRootPart.Position
            if (myPosition - otherPos).Magnitude <= AnticheatConfig.CrowdRadius then
                count = count + 1
            end
        end
    end

    if count >= AnticheatConfig.MaxCrowdCount then
        return true, "Mass Teleport / Crowd Detected (Count: " .. count .. ")"
    end

    return false
end

return CrowdCheck
