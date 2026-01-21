-- MapProtection (Honeypot)
-- Attempts to crash/hang Decompilers and Map Savers by creating infinite/deep structures.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Only run on client
if RunService:IsServer() then return end

local function createHoneypot()
    local honeypotName = "CachedData_" .. math.random(1000, 9999)
    local root = Instance.new("Folder")
    root.Name = honeypotName
    root.Parent = ReplicatedStorage -- Exposed to client

    -- Strategy 1: Deeply Nested Hierarchy
    -- Many serializers fail or stack overflow with excessive depth.
    local current = root
    for i = 1, 2500 do -- 2500 nested folders is usually enough to lag/crash recursive copiers
        local nextFolder = Instance.new("Folder")
        nextFolder.Name = "Data_" .. i
        nextFolder.Parent = current
        current = nextFolder
    end

    -- Strategy 2: Attribute Overload (Optional, can cause network lag if not careful, so kept light here)
    -- Some copiers crash when reading huge string attributes.
    root:SetAttribute("AntiSave", string.rep("0", 10000))
end

-- Delay creation slightly to ensure loading finishes first
task.delay(5, createHoneypot)
