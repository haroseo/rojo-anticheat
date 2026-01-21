local AnticheatConfig = require(game:GetService("ReplicatedStorage").Shared.AnticheatConfig)

local FlyCheck = {}
FlyCheck.__index = FlyCheck

function FlyCheck.new(player)
    local self = setmetatable({}, FlyCheck)
    self.Player = player
    self.LastY = nil
    self.AirTime = 0
    return self
end

function FlyCheck:Update(deltaTime)
    local character = self.Player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end

    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid or humanoid.Health <= 0 or humanoid.Sit then 
        self.AirTime = 0
        return 
    end

    local currentY = character.HumanoidRootPart.Position.Y
    local state = humanoid:GetState()

    -- If climbing, seated, or swimming, ignore
    if state == Enum.HumanoidStateType.Climbing or state == Enum.HumanoidStateType.Seated or state == Enum.HumanoidStateType.Swimming then
        self.AirTime = 0
        self.LastY = currentY
        return false
    end
    
    local isInAir = false
    
    -- Check if rising unexpectedly
    if self.LastY and currentY > self.LastY + 1 then -- Rising
        if state ~= Enum.HumanoidStateType.Jumping and state ~= Enum.HumanoidStateType.Freefall then
            -- Suspicious: Rising without jumping or falling (physics weirdness or fly)
             isInAir = true
        end
    end
    
    -- Simple raycast down to check if grounded
    local params = RaycastParams.new()
    params.FilterDescendantsInstances = {character}
    params.FilterType = Enum.RaycastFilterType.Exclude
    
    local rayResult = workspace:Raycast(character.HumanoidRootPart.Position, Vector3.new(0, -5, 0), params)
    
    if not rayResult then
        self.AirTime = self.AirTime + deltaTime
        
        -- High Jump Check
        if not self.JumpStartY then
            self.JumpStartY = self.LastY or currentY
        end
        local jumpHeight = currentY - self.JumpStartY
        if jumpHeight > AnticheatConfig.MaxJumpHeight then
             return true, string.format("Infinite Jump / High Jump (Height: %.1f)", jumpHeight)
        end
    else
        self.AirTime = 0
        self.JumpStartY = nil -- Reset jump start when grounded
    end

    self.LastY = currentY
    
    -- If in air for too long (e.g., > 10 seconds), suspicious
    if self.AirTime > 10 then
        return true, "Hovering/Floating for 10+ seconds"
    end

    return false
end

return FlyCheck
