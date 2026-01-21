    -- Discord Logging Disabled for Deployment
    -- WebhookURL = "", 

    -- Heartbeat / Integrity
    HeartbeatInterval = 5, -- Client sends ping every 5s
    HeartbeatTimeout = 15, -- Kick if no ping for 15s

    -- Detection Thresholds
    MaxWalkSpeed = 16,
    WalkSpeedTolerance = 4, -- Allow slight variations due to lag/physics
    
    MaxJumpHeight = 20, -- Allowed jump height (Studs). Standard jump is ~7.
    
    -- Crowd Control (Mass Teleport)
    CrowdRadius = 10, -- Radius to check for other players
    MaxCrowdCount = 5, -- Max players allowed in that radius
    
    -- Inventory / Tools
    BlacklistedTools = {
        "Btools",
        "Building Tools",
        "F3X",
        "Building Tools by F3X",
        "Dex",
        "Explorer"
    },

    -- Client Security
    ShowAnticheatGui = false, -- Whether to show a GUI (not used yet)
    AllowedGuis = { -- Whitelist for CoreGui checks
        "Chat",
        "BubbleChat",
        "RobloxGui",
        "TouchGui",
        "Freecam" -- Valid for Studio/Admins
    },

    MaxNoclipDetects = 3, -- How many times to detect before punishing
    
    -- Network
    MaxPing = 500, -- Ignore checks if ping is too high to prevent false positives
    
    -- Punishments
    KickMessage = "You have been kicked for suspicious activity.",
    BanMessage = "You have been banned for exploiting.",
}

return AnticheatConfig
