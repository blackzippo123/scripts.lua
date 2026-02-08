-- Blox Strike Simple Enemy ESP
-- Features: Enemy Only, Red Color, Only Alive Players, No Extra Lag

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local function ApplyESP(player)
    -- Do not apply ESP to ourselves
    if player == LocalPlayer then return end

    local function CreateHighlight()
        -- Wait for character to load
        local character = player.Character or player.CharacterAdded:Wait()
        
        -- Clean up any existing ESP to avoid duplication
        local existing = character:FindFirstChild("EnemyESP")
        if existing then existing:Destroy() end

        -- Create a new Highlight object
        local highlight = Instance.new("Highlight")
        highlight.Name = "EnemyESP"
        highlight.FillColor = Color3.fromRGB(255, 0, 0) -- Solid Red
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255) -- White Outline
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- Visible through walls
        highlight.Parent = character

        -- Performance-friendly loop to check team and health
        local connection
        connection = RunService.Heartbeat:Connect(function()
            if not character or not character.Parent then
                connection:Disconnect()
                return
            end

            local humanoid = character:FindFirstChild("Humanoid")
            
            -- Check: Is the player an enemy AND are they alive?
            local isEnemy = (player.Team ~= LocalPlayer.Team)
            local isAlive = (humanoid and humanoid.Health > 0)

            if isEnemy and isAlive then
                highlight.Enabled = true
            else
                highlight.Enabled = false
            end
        end)
    end

    -- Trigger when player respawns
    player.CharacterAdded:Connect(CreateHighlight)
    
    -- Trigger if player already has a character
    if player.Character then
        CreateHighlight()
    end
end

-- Initialize for current players
for _, p in ipairs(Players:GetPlayers()) do
    ApplyESP(p)
end

-- Initialize for players who join later
Players.PlayerAdded:Connect(ApplyESP)

print("ESP Loaded: Highlighting alive enemies in Red.")
