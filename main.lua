--[[ 
    Rock Logger (Full Data Capture) - Trigon Mobile Compatible
    Author: Omar's AI Helper

    Features:
    ✅ Logs rock spawn, removal, and health changes
    ✅ Saves Name, Position, Rarity, Health
    ✅ Appends all logs to rock_logs.txt in executor workspace
    ✅ Works on Trigon Mobile
]]--

local rockFolderName = "Resources" -- Change if your game uses a different folder
local logFileName = "rock_logs.txt"

local HttpService = game:GetService("HttpService")
local resourceFolder = workspace:FindFirstChild(rockFolderName)

if not resourceFolder then
    warn("[Rock Logger] Couldn't find '" .. rockFolderName .. "' folder in Workspace!")
    return
end

-- Safely append to file
local function writeLog(text)
    appendfile(logFileName, text .. "\n")
end

-- Get rarity if it's in an attribute or name
local function getRarity(rock)
    if rock:GetAttribute("Rarity") then
        return tostring(rock:GetAttribute("Rarity"))
    end
    local lowerName = rock.Name:lower()
    if lowerName:find("rare") then return "Rare" end
    if lowerName:find("epic") then return "Epic" end
    if lowerName:find("legendary") then return "Legendary" end
    return "Common"
end

-- Get health if it exists
local function getHealth(rock)
    if rock:FindFirstChild("Health") and rock.Health:IsA("NumberValue") then
        return rock.Health.Value
    elseif rock:FindFirstChild("Humanoid") then
        return rock.Humanoid.Health
    end
    return "Unknown"
end

-- Format rock info into a log string
local function formatRockInfo(rock, action)
    local pos
    if rock.PrimaryPart then
        pos = rock.PrimaryPart.Position
    elseif rock:IsA("Model") then
        pos = rock:GetModelCFrame().p
    else
        pos = Vector3.new(0, 0, 0)
    end

    local rarity = getRarity(rock)
    local health = getHealth(rock)

    return string.format("[%s] %s rock: %s | Pos: (%.2f, %.2f, %.2f) | Rarity: %s | Health: %s",
        os.date("%H:%M:%S"), action, rock.Name, pos.X, pos.Y, pos.Z, rarity, tostring(health))
end

-- Log a rock event
local function logRock(rock, action)
    local logText = formatRockInfo(rock, action)
    print(logText)
    writeLog(logText)
end

-- Track health changes
local function trackHealth(rock)
    local healthObj
    if rock:FindFirstChild("Health") and rock.Health:IsA("NumberValue") then
        healthObj = rock.Health
    elseif rock:FindFirstChild("Humanoid") then
        healthObj = rock.Humanoid
    end

    if healthObj then
        healthObj:GetPropertyChangedSignal("Health"):Connect(function()
            logRock(rock, "Health Update")
        end)
    end
end

-- Log already existing rocks
for _, obj in pairs(resourceFolder:GetDescendants()) do
    if obj:IsA("Model") and obj.Name:lower():find("rock") then
        logRock(obj, "Existing")
        trackHealth(obj)
    end
end

-- Detect new rocks
resourceFolder.DescendantAdded:Connect(function(obj)
    if obj:IsA("Model") and obj.Name:lower():find("rock") then
        logRock(obj, "Spawned")
        trackHealth(obj)
    end
end)

-- Detect rock removal
resourceFolder.DescendantRemoving:Connect(function(obj)
    if obj:IsA("Model") and obj.Name:lower():find("rock") then
        logRock(obj, "Removed")
    end
end)

print("[Rock Logger] Started logging. Outputting to: " .. logFileName)
