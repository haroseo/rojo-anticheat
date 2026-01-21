local AnticheatConfig = require(game:GetService("ReplicatedStorage").Shared.AnticheatConfig)

local InventoryCheck = {}
InventoryCheck.__index = InventoryCheck

function InventoryCheck.new(player)
    local self = setmetatable({}, InventoryCheck)
    self.Player = player
    self.LastCheckTime = 0
    return self
end

function InventoryCheck:Update(deltaTime)
    -- Check periodically, e.g., every 2 seconds
    local now = os.clock()
    if now - self.LastCheckTime < 2 then return false end
    self.LastCheckTime = now

    local function isBlacklisted(tool)
        if not tool:IsA("Tool") and not tool:IsA("HopperBin") then return false end
        for _, name in ipairs(AnticheatConfig.BlacklistedTools) do
            if tool.Name:lower():find(name:lower()) then
                return true, tool.Name
            end
        end
        return false
    end

    -- Check Backpack
    for _, item in ipairs(self.Player.Backpack:GetChildren()) do
        local detected, name = isBlacklisted(item)
        if detected then
            return true, "Illegal Tool in Backpack: " .. name
        end
    end

    -- Check Character (Equipped)
    if self.Player.Character then
        for _, item in ipairs(self.Player.Character:GetChildren()) do
            local detected, name = isBlacklisted(item)
            if detected then
                return true, "Illegal Tool Equipped: " .. name
            end
        end
    end

    return false
end

return InventoryCheck
