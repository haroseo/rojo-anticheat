local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local AnticheatConfig = require(ReplicatedStorage.Shared.AnticheatConfig)
-- local WebhookService = require(ServerScriptService.Server.WebhookService) -- Disabled

-- Import Checks
local Checks = {
    Speed = require(ServerScriptService.Server.Checks.SpeedCheck),
    Fly = require(ServerScriptService.Server.Checks.FlyCheck),
    Noclip = require(ServerScriptService.Server.Checks.NoclipCheck),
    Crowd = require(ServerScriptService.Server.Checks.CrowdCheck),
    Inventory = require(ServerScriptService.Server.Checks.InventoryCheck),
}

-- Create RemoteEvent for Client Detection
local DetectionEvent = Instance.new("RemoteEvent")
DetectionEvent.Name = "AnticheatEvent"
DetectionEvent.Parent = ReplicatedStorage

-- Heartbeat Tracking
local lastHeartbeat = {}

DetectionEvent.OnServerEvent:Connect(function(player, checkName, details)
    if checkName == "Heartbeat" then
        lastHeartbeat[player.UserId] = os.clock()
        return
    end

    warn(string.format("CLIENT DETECTION: %s for %s - %s", player.Name, checkName, details))
    -- WebhookService.SendLog(player, checkName .. " (Client)", details)
    pcall(function() player:Kick(AnticheatConfig.KickMessage) end)
end)

local activeChecks = {}

local function initializeChecks(player)
    activeChecks[player.UserId] = {}
    for name, checkModule in pairs(Checks) do
        activeChecks[player.UserId][name] = checkModule.new(player)
    end
end

local function cleanupChecks(player)
    activeChecks[player.UserId] = nil
    lastHeartbeat[player.UserId] = nil
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        -- Give character a moment to load
        task.wait(1)
        task.wait(1)
        lastHeartbeat[player.UserId] = os.clock() -- Initialize heartbeat
        initializeChecks(player)
    end)
    
    player.CharacterRemoving:Connect(function()
        cleanupChecks(player)
    end)
end)

Players.PlayerRemoving:Connect(cleanupChecks)

RunService.Heartbeat:Connect(function(deltaTime)
    for userId, checks in pairs(activeChecks) do
        local player = Players:GetPlayerByUserId(userId)
        if player then
            -- Integrity Check (Heartbeat)
            if lastHeartbeat[userId] and (os.clock() - lastHeartbeat[userId] > AnticheatConfig.HeartbeatTimeout) then
                warn("ANTICHEAT: Client Integrity / Heartbeat Timeout - " .. player.Name)
                pcall(function() player:Kick(AnticheatConfig.KickMessage) end)
                cleanupChecks(player)
                break
            end

            for checkName, checkInstance in pairs(checks) do
                local detected, reason = checkInstance:Update(deltaTime)
                
                if detected then
                    warn(string.format("ANTICHEAT: Detected %s for %s - %s", player.Name, checkName, reason))
                    
                    -- Log to Discord
                    -- WebhookService.SendLog(player, checkName, reason)
                    
                    -- Punish (Kick)
                    -- In a real scenario, you might want to debounce this or use a violation counter
                    -- For now, we kick immediately for demonstration, but wrappped in pcall
                     pcall(function()
                        player:Kick(AnticheatConfig.KickMessage)
                    end)
                    
                    cleanupChecks(player)
                    break -- Stop processing other checks if kicked
                end
            end
        else
            activeChecks[userId] = nil
        end
    end
end)
