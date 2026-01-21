local AnticheatConfig = require(game:GetService("ReplicatedStorage").Shared.AnticheatConfig)

local SpeedCheck = {}
SpeedCheck.__index = SpeedCheck

function SpeedCheck.new(player)
    local self = setmetatable({}, SpeedCheck)
    self.Player = player
    self.LastPosition = nil
    self.LastCheckTime = os.clock()
    return self
end

function SpeedCheck:Update(deltaTime)
    local character = self.Player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid or humanoid.Health <= 0 then return end

    local currentPos = character.HumanoidRootPart.Position
    local now = os.clock()

    if self.LastPosition then
        -- Calculate horizontal distance (ignore Y axis for walkspeed)
        local distance = (Vector3.new(currentPos.X, 0, currentPos.Z) - Vector3.new(self.LastPosition.X, 0, self.LastPosition.Z)).Magnitude
        
        -- Expected max distance = WalkSpeed * TimeDelta + Tolerance
        local allowedSpeed = humanoid.WalkSpeed
        local maxDistance = (allowedSpeed * deltaTime) + AnticheatConfig.WalkSpeedTolerance
        
        -- If player moved significantly more than allowed
        if distance > maxDistance and humanoid:GetState() ~= Enum.HumanoidStateType.Teleporting then
            -- We assume deltaTime is small, so this is instant velocity check
            return true, string.format("Speed: %.2f, Allowed: %.2f", distance/deltaTime, allowedSpeed)
        end
    end

    self.LastPosition = currentPos
    self.LastCheckTime = now
    return false
end

return SpeedCheck
