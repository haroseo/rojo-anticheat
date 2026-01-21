local AnticheatConfig = require(game:GetService("ReplicatedStorage").Shared.AnticheatConfig)

local NoclipCheck = {}
NoclipCheck.__index = NoclipCheck

function NoclipCheck.new(player)
    local self = setmetatable({}, NoclipCheck)
    self.Player = player
    self.LastPosition = nil
    return self
end

function NoclipCheck:Update(deltaTime)
    local character = self.Player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    local currentPos = character.HumanoidRootPart.Position

    if self.LastPosition then
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = {character}
        params.FilterType = Enum.RaycastFilterType.Exclude
        
        local direction = currentPos - self.LastPosition
        if direction.Magnitude > 0 then
            local result = workspace:Raycast(self.LastPosition, direction, params)
            
            if result and result.Instance.CanCollide then
                self.LastPosition = currentPos
                return true, "Passed through: " .. result.Instance.Name
            end
        end
    end

    self.LastPosition = currentPos
    return false
end

return NoclipCheck
