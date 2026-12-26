--[[
  I have no fucking idea on how to deobfuscate this cause it's not working when I obfuscate. Also pls don't skid or steal
--]]
---====== Safe sprint loader (I want this script to be as long as possible) ======---
task.spawn(function()
loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Doors-Nightmare-Mode-Fixed/refs/heads/main/Sprint%20system.lua"))()
end)
---====== Custom guiding light music ======---
task.spawn(function()
local filename = "custom_music_guiding_light.mp3"
local url = "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/ScreenRecording_06-07-2026%2010-21-18_1.mp3"

if not isfile(filename) then
    local success, response = pcall(function()
        return game:HttpGet(url)
    end)
    
    if success and response then
        writefile(filename, response)
    else
        warn("Failed to download the music file.")
        return
    end
end

local asset = getcustomasset(filename)

local localPlayer = game.Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local healthMusic = playerGui:WaitForChild("MainUI"):WaitForChild("Initiator"):WaitForChild("Main_Game"):WaitForChild("Health"):WaitForChild("Music"):WaitForChild("Blue")

healthMusic.SoundId = asset
if healthMusic.IsPlaying then
    healthMusic:Stop()
    healthMusic:Play()
end
end)

---====== Custom area titles ======---
task.spawn(function()
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local TitleLocation
pcall(function()
	local funcs = loadstring(game:HttpGet("https://github.com/localplayerr/Doors-stuff/raw/refs/heads/main/Functions"))()
	if type(funcs) == "table" and type(funcs.TitleLocation) == "function" then
		TitleLocation = funcs.TitleLocation
	end
end)

if not TitleLocation then
	TitleLocation = function(text, duration)
		duration = duration or 5
		local playerGui = LocalPlayer:WaitForChild("PlayerGui")
		local mainUI = playerGui:FindFirstChild("MainUI")

		if mainUI and mainUI:FindFirstChild("Initiator") then
			local ok = pcall(function()
				local mainGame = require(mainUI.Initiator.Main_Game)
				if mainGame and mainGame.caption then
					mainGame.caption(text, true)
				end
			end)
			if ok then return end
		end

		local gui = Instance.new("ScreenGui")
		gui.Name = "CustomRoomTitle"
		gui.ResetOnSpawn = false
		gui.Parent = playerGui

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(0.6, 0, 0.08, 0)
		label.Position = UDim2.new(0.2, 0, 0.15, 0)
		label.BackgroundTransparency = 1
		label.Text = text
		label.TextColor3 = Color3.fromRGB(255, 235, 200)
		label.TextStrokeTransparency = 0.3
		label.Font = Enum.Font.Oswald
		label.TextScaled = true
		label.TextTransparency = 1
		label.Parent = gui

		TweenService:Create(label, TweenInfo.new(0.6), { TextTransparency = 0 }):Play()
		task.wait(duration)
		local fadeOut = TweenService:Create(label, TweenInfo.new(0.8), { TextTransparency = 1 })
		fadeOut:Play()
		fadeOut.Completed:Wait()
		gui:Destroy()
	end
end

local function getOrCreateSound(url, fileName)
	local fullPath = fileName .. ".mp3"

	if not (writefile and getcustomasset) then
		return nil
	end

	if isfile and isfile(fullPath) and readfile then
		local content = readfile(fullPath)
		if #content < 500 or content:find("<!DOCTYPE html>") or content:find("404: Not Found") then
			if delfile then delfile(fullPath) end
		end
	end

	if not (isfile and isfile(fullPath)) then
		local success, data = pcall(function()
			return game:HttpGet(url)
		end)
		if success and data and #data > 500 and not data:find("<!DOCTYPE html>") then
			writefile(fullPath, data)
		else
			warn("[Nightmare Titles] Failed to download audio:", url)
			return nil
		end
	end

	local ok, asset = pcall(function()
		return getcustomasset(fullPath)
	end)
	return ok and asset or nil
end

local function playCustomSound(soundId, maxDuration, playbackSpeed, customVolume)
	if not soundId or soundId == "" then return end

	local sound = Instance.new("Sound")
	sound.SoundId = soundId
	sound.Volume = customVolume or 1.3
	sound.PlaybackSpeed = playbackSpeed or 1
	sound.Parent = SoundService
	sound:Play()

	if maxDuration then
		task.delay(maxDuration, function()
			if sound and sound.Parent then
				local tween = TweenService:Create(sound, TweenInfo.new(0.5), { Volume = 0 })
				tween:Play()
				tween.Completed:Connect(function()
					sound:Stop()
					sound:Destroy()
				end)
			end
		end)
	else
		task.delay(30, function()
			if sound and sound.Parent then
				sound:Destroy()
			end
		end)
	end
end

local function checkForHerb(roomInstance)
	if not roomInstance then return false end
	if roomInstance:FindFirstChild("Green_Herb") then return true end
	if roomInstance:FindFirstChild("Assets") and roomInstance.Assets:FindFirstChild("Green_Herb") then return true end
	for _, desc in ipairs(roomInstance:GetDescendants()) do
		if desc.Name == "Green_Herb" then
			return true
		end
	end
	return false
end

local triggeredRooms = {}

local function onRoomEntered(roomValue)
	if triggeredRooms[roomValue] then return end
	triggeredRooms[roomValue] = true

	task.spawn(function()
		local currentRoom = workspace.CurrentRooms:FindFirstChild(tostring(roomValue))

		if roomValue == 1 then
			task.spawn(TitleLocation, "The Nightmare Hotel", 5)
			local soundAsset = getOrCreateSound("https://github.com/kodbolx/kodbolhub/blob/main/Nightmare%20Mode/Sounds/entrance.mp3?raw=true", "NightmareHotelEntrance")
			playCustomSound(soundAsset)

		elseif roomValue == 49 then
			task.spawn(TitleLocation, "The Old Library", 5)
			local soundAsset = getOrCreateSound("https://github.com/idkman60093/Audio/raw/refs/heads/main/LibraryTitleSound.mp3", "LibraryTitleSound")
			playCustomSound(soundAsset)

		elseif roomValue == 52 then
			task.spawn(TitleLocation, "The Darkness", 5)
			playCustomSound("rbxassetid://126711047271197", nil, 0.5, 3.5)

		elseif roomValue == 89 then
			task.spawn(TitleLocation, "The Courtyard", 5)
			local soundAsset = getOrCreateSound("https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/LA_The_Courtyard_in-game%20(2).mp3", "CourtyardEntrance")
			playCustomSound(soundAsset)

		elseif roomValue == 90 then
			task.spawn(TitleLocation, "The Garden", 5)
			local soundAsset = getOrCreateSound("https://github.com/Sosnen/Ping-s-Dumbass-projects-/blob/main/Dark-Depths_Entrencebetter.mp3?raw=true", "LonelyGardenEntrance")
			playCustomSound(soundAsset)

		elseif roomValue == 100 then
			task.spawn(TitleLocation, "The Abandoned Power Station", 5)
			local soundAsset = getOrCreateSound("https://github.com/XAtomMaster339871/dkrsoilcfrkjghfhgrthngnrtuyghrtuhngur/raw/refs/heads/main/chasesc9.mp3", "PowerStationEntrance")
			playCustomSound(soundAsset, 1.5)
		end

		if checkForHerb(currentRoom) then
			task.spawn(TitleLocation, "The Infirmary", 5)
			local soundAsset = getOrCreateSound("https://github.com/Sosnen/Ping-s-Dumbass-projects-/blob/main/Ambience_Infirmary_Entrence.mp3?raw=true", "InfirmaryEntrance")
			playCustomSound(soundAsset)
		end
	end)
end

ReplicatedStorage.GameData.LatestRoom.Changed:Connect(onRoomEntered)
onRoomEntered(ReplicatedStorage.GameData.LatestRoom.Value)
end)

--====== Caption text ======---
task.spawn(function()
local function caption(text)
require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game).caption(text, true)
end

caption("You have executed nightmare mode made by Kodbol")
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
caption("Nightmare mode initiated")
task.wait(2)
caption("Made by Kodbol (Scripter) and Asif (Helper)")
task.wait(2)
caption("Fixed by Noob_Playzz")
end)

---====== [{(*ENTITY ATTACK LOOPS*)}] ======---
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()

---====== Hungry ======---
task.spawn(function()
while true do
task.wait(math.random(6, 100))
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer

local function spawnShocker()
    local character = player.Character or player.CharacterAdded:Wait()
    local humanoid = character:WaitForChild("Humanoid")
    local rootPart = character:WaitForChild("HumanoidRootPart")

    local shockerModel = game:GetObjects("rbxassetid://91149449465537")[1]
    shockerModel.PrimaryPart = shockerModel:FindFirstChild("HumanoidRootPart") or shockerModel:FindFirstChildWhichIsA("Part")
    
    local camera = Workspace.CurrentCamera
    shockerModel:SetPrimaryPartCFrame(camera.CFrame * CFrame.new(0, 0, -7))
    shockerModel.Parent = Workspace

    local oogaBoogaaPart = shockerModel:WaitForChild("OOGA BOOGAAAA")
    local horrorScream = oogaBoogaaPart:WaitForChild("HORROR SCREAM 15")

    local lookDuration = 3
    local startTime = tick()

    while true do
        task.wait(0.1)

        if not character or not rootPart or humanoid.Health <= 0 then
            break
        end

        local angle = (oogaBoogaaPart.Position - rootPart.Position).Unit
        local direction = camera.CFrame.LookVector

        if angle:Dot(direction) > 0.9 then
            if tick() - startTime >= lookDuration then
                horrorScream:Play()
                humanoid:TakeDamage(30)

                if humanoid.Health <= 0 then
                    ReplicatedStorage.GameStats["Player_" .. player.Name].Total.DeathCause.Value = "Shocker"
                    firesignal(ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, {
                        "Oh I wasn't expecting you to find this place",
                        "Oh you died to this one",
						"It doesn't like to be starred at",
						"So maybe call it hungry",
						"Anyway it would help me if you tried again"
                    }, "Yellow")
                end

                local speed = 10
                local targetPosition = rootPart.Position

                while oogaBoogaaPart.Position.Y > targetPosition.Y do
                    local directionToPlayer = (targetPosition - oogaBoogaaPart.Position).Unit
                    oogaBoogaaPart.Position = oogaBoogaaPart.Position + directionToPlayer * speed * 0.1
                    task.wait(0.1)
                end

                break
            end
        else
            break
        end
    end
    if oogaBoogaaPart and oogaBoogaaPart.Parent then
        oogaBoogaaPart.CanCollide = false
        oogaBoogaaPart.Anchored = false
    end

    task.wait(3)
    if shockerModel and shockerModel.Parent then
        shockerModel:Destroy()
    end

    ---====== One-time achievement lock ======---
    if workspace:GetAttribute("ShockerAchievementExecuted") then
        return
    end

    workspace:SetAttribute("ShockerAchievementExecuted", true)
    ---====== Load achievement giver ======---
    local achievementGiver = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()

    ---====== Display achievement ======---
    achievementGiver({
        Title = "Hungry Experience",
        Desc = "I want to eat you",
        Reason = "Encounter Hungry",
        Image = "rbxassetid://89349495921113"
    })
end

spawnShocker()
end
end)

---====== fire guardian ======---
task.spawn(function()
	local LatestRoom = game:GetService("ReplicatedStorage").GameData.LatestRoom
	local SoundService = game:GetService("SoundService")

	local function playGitHubAudio(rawUrl, fileName, volume)
		if isfile and isfile(fileName) and readfile then
			local data = readfile(fileName)
			if #data < 500 or data:find("<!DOCTYPE html>") then
				if delfile then delfile(fileName) end
			end
		end

		if not isfile(fileName) then
			local success, audioData = pcall(function()
				return game:HttpGet(rawUrl)
			end)
			if success and audioData and #audioData > 500 and not audioData:find("<!DOCTYPE html>") then
				writefile(fileName, audioData)
			else
				warn("[Fire Guardian] Failed to download sound:", rawUrl)
				return
			end
		end

		local getAsset = getcustomasset or getsynasset
		local success, assetId = pcall(function()
			return getAsset(fileName)
		end)

		if success and assetId then
			local sound = Instance.new("Sound")
			sound.SoundId = assetId
			sound.Volume = volume or 3
			sound.Parent = SoundService
			sound:Play()
			sound.Ended:Connect(function()
				sound:Destroy()
			end)
		else
			warn("[Fire Guardian] Failed to play local asset:", fileName)
		end
	end

while true do
task.wait(180)
if LatestRoom.Value ~= 50 and LatestRoom.Value ~= 100 then
local soundUrl = "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/main/Video%20Project%205.mp3"

playGitHubAudio(soundUrl, "FireGuardianWarn.mp3", 3)

--- wait until room is changed
LatestRoom.Changed:Wait()
playGitHubAudio(soundUrl, "FireGuardianSpawn.mp3", 3)
--- make room red
local function makeCurrentRoomRed()
    local TweenService = game:GetService("TweenService")
    local tweenInfo = TweenInfo.new(2)
    
    -- Create the temporary ColorCorrectionEffect
    local colorEffect = Instance.new("ColorCorrectionEffect")
    colorEffect.Name = "Jen"
    colorEffect.Brightness = 0.05
    colorEffect.Contrast = 0
    colorEffect.Saturation = 0
    colorEffect.TintColor = Color3.fromRGB(255, 255, 255)
    colorEffect.Enabled = true
    colorEffect.Parent = game:GetService("Lighting")

    -- Fade screen to red (2 seconds)
    local fadeIn = TweenService:Create(colorEffect, tweenInfo, {
        Contrast = 1,
        Saturation = 1,
        TintColor = Color3.fromRGB(255, 0, 0),
    })
    fadeIn:Play()
    fadeIn.Completed:Wait()

    -- Fade screen back to normal (2 seconds)
    local fadeOut = TweenService:Create(colorEffect, tweenInfo, {
        Contrast = 0,
        Saturation = 0,
        TintColor = Color3.fromRGB(255, 255, 255),
        Brightness = 0,
    })
    fadeOut:Play()
    fadeOut.Completed:Wait()
    
    -- Clean up effect
    colorEffect:Destroy()
end

task.spawn(makeCurrentRoomRed)

--- load spawner
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Modified%20spawner.lua"))()

--- create entity
local EntityConfig = {
    Model = "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/fire%20guardian%20remake.rbxm",
    CustomName = "Fire Guardian",

    Speed = 150,
    DelayTime = 4,
    HeightOffset = 0,
    BackwardsMovement = false,

    Rebounding = {
        Enabled = false,
        Min = 1,
        Max = 2,
        Delay = 0.75,
    },

    FlickerLights = { false, 0.5 },
    BreakLights = true,
    CamShake = { true, { 1.5, 20, 0.1, 1 }, 100 },

    CanKill = true,
    KillRange = 40,

    Jumpscare = {
        true,
        {
            Image1 = "rbxassetid://0",
            Image2 = "rbxassetid://12827419282",
            Sound1 = { "0", { Volume = 1 } },
            Sound2 = { "0", { Volume = 1.5 } },
            Tease = { false, Min = 3, Max = 8 },
            Flashing = { true, Color3.fromRGB(255, 0, 0) },
            Shake = true,
        },
    },

    CustomDialog = {
        "You died to an entity known as fire guardian",
        "It cues it's arrival by making a loud noise and turning the lights red",
        "Hide..."
    },
}

--- safe loader
local entity = Spawner.createEntity(EntityConfig)
if not entity then
    warn("Failed to create entity")
    return
end

--- advanced
entity.Debug.OnEntitySpawned = function()
    print ("Entity has spawned!")
end

entity.Debug.OnEntityStartMoving = function()
    print ("Entity has started moving!")
end

entity.Debug.OnEntityEnteredRoom = function(room)
    print("Entity has entered room!")
end

entity.Debug.OnEntityFinishedRebound = function()
    print("Entity rebounding is set to false")
end

entity.Debug.OnLookAtEntity = function()
    print("Player has looked at entity!")
end

entity.Debug.OnDeath = function()
    local SoundService = game:GetService("SoundService")

local function playGitHubAudio(rawUrl, fileName, volume, looped)
    if not isfile(fileName) then
        local success, audioData = pcall(function()
            return game:HttpGet(rawUrl)
        end)
        
        if success and audioData then
            writefile(fileName, audioData)
        else
            warn("Failed to download audio from GitHub: " .. tostring(rawUrl))
            return
        end
    end

    local assetFunc = getcustomasset or getsynasset
    local success, assetId = pcall(function()
        return assetFunc(fileName)
    end)

    if not success or not assetId then
        warn("Failed to load local audio asset: " .. fileName)
        return
    end

    local sound = Instance.new("Sound")
    sound.SoundId = assetId
    sound.Volume = volume or 3
    sound.Looped = looped or false
    sound.Parent = SoundService
    sound:Play()

    if not sound.Looped then
        sound.Ended:Connect(function()
            sound:Destroy()
        end)
    end

    return sound
end

playGitHubAudio(
    "https://github.com/beanzjsjwj/doors-monsters-models/raw/refs/heads/main/fuzzy-jumpscare-80560.mp3",
    "FireGuardiankill.mp3",
    10,
    false
)
end

entity.Debug.OnEntityDespawned = function()
    print("Entity has despawned!")
end

--- Run entity
Spawner.runEntity(entity)
end
end
end)

---====== The Conjoinment ======---
task.spawn(function()
local LatestRoom = game:GetService("ReplicatedStorage").GameData.LatestRoom
while true do
task.wait(500)
if LatestRoom.Value ~= 50 and LatestRoom.Value ~= 100 then
--- load spawner
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Modified%20spawner.lua"))()

--- create entity
local EntityConfig = {
    Model = "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/conjoinment.rbxm",
    CustomName = "The conjoinment",
    Speed = 200,
    DelayTime = 4,
    HeightOffset = 1,
    BackwardsMovement = false,

    Rebounding = {
        Enabled = true,
        Min = 4,
        Max = 6,
        Delay = 0.1,
    },

    FlickerLights = { true, 1 },
    BreakLights = true,
    CamShake = { true, { 1.5, 30, 0.1, 1 }, 100 },
    CanKill = true,
    KillRange = 40,

    Jumpscare = {
        true,
        {
            Image1 = "rbxassetid://00000000000000",
            Image2 = "rbxassetid://97775542646419",
            Sound1 = { "0000000000", { Volume = 0 } },
            Sound2 = { "0000000000", { Volume = 0 } },
            Tease = { false, Min = 3, Max = 8 },
            Flashing = { true, Color3.fromRGB(255, 0, 0) },
            Shake = true,
        },
    },

    CustomDialog = {
        "You died to The Conjoinment",
        "Hide when you hear it's arrival!",
    },
}

--- safe check
local entity = Spawner.createEntity(EntityConfig)
if not entity then
    warn("Failed to create entity")
    return
end

--- advanced
entity.Debug.OnEntitySpawned = function()
    print("Entity has spawned!")
end

entity.Debug.OnEntityStartMoving = function()
    print("Entity has started moving")
end

entity.Debug.OnEntityEnteredRoom = function(room)
    print("Entity has entered room")
end

entity.Debug.OnEntityFinishedRebound = function()
    print("Entity has finished rebounding!")
end

entity.Debug.OnLookAtEntity = function()
    print("Player has looked at entity")
end

entity.Debug.OnDeath = function()
    
	local url = "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/MYEARS.mp3.mpeg"
	local file = "conjoinmentjumpscare.mp3"

	if not isfile(file) then
		writefile(file, game:HttpGet(url))
	end

	local sound = Instance.new("Sound")
	sound.SoundId = getcustomasset(file)
	sound.Volume = 10
	task.spawn(function()
	sound:Play()
	end)
end

entity.Debug.OnEntityDespawned = function()
-- load giver
local achievementGiver = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()

-- display achievement
achievementGiver({
    Title = "Double Trouble",
    Desc = "It wasn't just your vision blurring",
    Reason = "Encounter and survive the conjoinment",
    Image = "rbxassetid://13858222255541"
})
end

--- run entity
Spawner.runEntity(entity)
end
end
end)

---====== Silent ======---
task.spawn(function()
local LatestRoom = game:GetService("ReplicatedStorage").GameData.LatestRoom
while true do
task.wait(math.random(200, 220))
if LatestRoom.Value ~= 50 and LatestRoom.Value ~= 100 then
--- load spawner
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Modified%20spawner.lua"))()

local fileName = "SilentArrivalSpawn.mp3"
local soundUrl = "https://github.com/idkman60093/Audio/raw/refs/heads/main/Silent%20Arrival%20Sound.mp3"

local jumpFileName = "A-300_Jumpscare.mp3"
local jumpSoundUrl = "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/A-300_Entity_Spawning.mp3.mpeg"

if not isfile(fileName) then
    writefile(fileName, game:HttpGet(soundUrl))
end

if not isfile(jumpFileName) then
    writefile(jumpFileName, game:HttpGet(jumpSoundUrl))
end

--- Helpers
local function playSpawnSound()
    local success, assetId = pcall(function() return getcustomasset(fileName) end)
    if success then
        local sound = Instance.new("Sound")
        sound.SoundId = assetId
        sound.Volume = 3
        sound.Parent = game:GetService("SoundService")
        sound:Play()
        game:GetService("Debris"):AddItem(sound, 10)
    end
end

local function makeCurrentRoomBlue()
    local TweenService = game:GetService("TweenService")
    local Players = game:GetService("Players")

    local localPlayer = Players.LocalPlayer
    local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
    local hrp = character:WaitForChild("HumanoidRootPart")

    local TWEEN_INFO = TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local TARGET_COLOR = Color3.fromRGB(0, 0, 255) -- Pure Blue

    local function getCurrentRoom()
        local workspaceRooms = workspace:FindFirstChild("CurrentRooms") or workspace:FindFirstChild("Rooms")
        if not workspaceRooms then return nil end
        
        local currentRoomValue = workspace:FindFirstChild("CurrentRoom")
        if currentRoomValue and workspaceRooms:FindFirstChild(tostring(currentRoomValue.Value)) then
            return workspaceRooms[tostring(currentRoomValue.Value)]
        end
        
        local closestRoom = nil
        local shortestDistance = math.huge
        
        for _, room in ipairs(workspaceRooms:GetChildren()) do
            local base = room:FindFirstChild("RoomStart") or room:FindFirstChild("PrimaryPart") or room:FindFirstChildWhichIsA("BasePart")
            if base then
                local distance = (hrp.Position - base.Position).Magnitude
                if distance < shortestDistance then
                    shortestDistance = distance
                    closestRoom = room
                end
            end
        end
        return closestRoom
    end

    local currentRoom = getCurrentRoom()

    if currentRoom then
        for _, obj in ipairs(currentRoom:GetDescendants()) do
            if obj:IsA("Model") and obj.Name == "LightStand" then
                for _, item in ipairs(obj:GetDescendants()) do
                    if item:IsA("Light") then
                        TweenService:Create(item, TWEEN_INFO, { Color = TARGET_COLOR }):Play()
                    elseif item:IsA("BasePart") then
                        if item.Name == "LightFixture" or item.Name == "Neon" or item.Material == Enum.Material.Neon then
                            item.Material = Enum.Material.Neon
                            TweenService:Create(item, TWEEN_INFO, { Color = TARGET_COLOR }):Play()
                        end
                    end
                end
            end
        end
    end
end

--- jumpscare
local isKilling = false
local function startCustomJumpscare(targetEntity)
    if isKilling then return end
    isKilling = true

    local customJumpSound
    local customSuccess, customAssetId = pcall(function() return getcustomasset(jumpFileName) end)

    local player = game.Players.LocalPlayer
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local cam = workspace.CurrentCamera

    if root then root.Anchored = true end

    local freezePos = targetEntity:GetPivot()
    local freezeConnection = game:GetService("RunService").Heartbeat:Connect(function()
        if targetEntity and targetEntity.Parent then
            targetEntity:PivotTo(freezePos)
        end
    end)

    cam.CameraType = Enum.CameraType.Scriptable
    local camConnection = game:GetService("RunService").RenderStepped:Connect(function()
        if targetEntity and targetEntity.Parent then
            local p = targetEntity:FindFirstChild("HumanoidRootPart") or targetEntity:FindFirstChildWhichIsA("BasePart")
            if p then
                cam.CFrame = CFrame.new(cam.CFrame.Position, p.Position)
            end
        end
    end)

    if customSuccess then
        customJumpSound = Instance.new("Sound")
        customJumpSound.SoundId = customAssetId
        customJumpSound.Volume = 10
        customJumpSound.Parent = game:GetService("SoundService")
        customJumpSound:Play()
    end

    task.wait(0.15)

    local s = Instance.new("Sound")
    s.SoundId = "rbxassetid://7017782324"
    s.PlaybackSpeed = 1.7
    s.Volume = 0
    s.Parent = game:GetService("SoundService")
    s:Play()

    local fadeTween = game:GetService("TweenService"):Create(s, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Volume = 2.5 })
    fadeTween:Play()

    task.wait(2.85)

    freezeConnection:Disconnect()
    camConnection:Disconnect()
    s:Destroy()
    
    if customJumpSound then customJumpSound:Destroy() end
    if targetEntity and targetEntity.Parent then targetEntity:Destroy() end

    if hum then hum.Health = 0 end
    if char then char:BreakJoints() end
    
    if root then root.Anchored = false end
    cam.CameraType = Enum.CameraType.Custom
    isKilling = false
end

--- create entity
local entity = Spawner.createEntity({
    CustomName = "Silent",
    Model = "https://github.com/kodbolx/kodbolhub/raw/400fd27e0297d11ec3c3a020e97dca02cbd0c1c2/Nightmare%20Mode/Models/Slient.rbxm",
    Speed = 250,
    DelayTime = 2,
    HeightOffset = 1.5,
    CanKill = false,
    KillRange = 50,
    BackwardsMovement = false,
    BreakLights = true,
    FlickerLights = { false, 1 },
    Cycles = {
        Min = 3,
        Max = 3,
        WaitTime = 0.5,
    },
    CamShake = {
        true,
        { 3.5, 20, 0.1, 1 },
        100,
    },
    Jumpscare = { false },
    CustomDialog = { "You died to an entity known as silent", "This entity is very powerful", "Hide when yhe lights turn blue", "Good luck..." }
})

--- Callbacks
local entityActive = false

entity.Debug.OnEntitySpawned = function()
    entityActive = true
    task.spawn(playSpawnSound)
    makeCurrentRoomBlue()

    task.spawn(function()
        local DETECTION_RANGE = 50
        while entityActive and not isKilling do
            task.wait(0.05)
            local player = game.Players.LocalPlayer
            local char = player.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local isHiding = player:GetAttribute("Hiding") == true or (char and (char:GetAttribute("Hiding") == true or char:FindFirstChild("Hidden")))
            local target = workspace:FindFirstChild("Silent")

            if root and target and not isHiding then
                local entityPart = target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart")
                if entityPart then
                    local distance = (root.Position - entityPart.Position).Magnitude
                    if distance <= DETECTION_RANGE then
                        local rayParams = RaycastParams.new()
                        rayParams.FilterDescendantsInstances = { char, target }
                        rayParams.FilterType = Enum.RaycastFilterType.Exclude

                        local ray = workspace:Raycast(entityPart.Position, (root.Position - entityPart.Position).Unit * distance, rayParams)
                        if not ray then
                            startCustomJumpscare(target)
                            break
                        end
                    end
                end
            end
        end
    end)
end

entity.Debug.OnEntityDespawned = function()
    entityActive = false
    print("Silent destroyed/despawned")

    if not getgenv().SilentAchievementExecuted then
        getgenv().SilentAchievementExecuted = true

        loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()({
            Title = "Scared",
            Desc = "I won't harm you",
            Reason = "Encounter Silent",
            Image = "rbxassetid://70697566673795",
        })
    end
end

--- Run entity
Spawner.runEntity(entity)
end
end
end)

---====== Fear ======---
task.spawn(function()
local LatestRoom = game:GetService("ReplicatedStorage").GameData.LatestRoom
while true do
task.wait(math.random(280, 350))
if LatestRoom.Value ~= 50 and LatestRoom.Value ~= 100 then
--- Load spawner
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Modified%20spawner.lua"))()
local TweenService = game:GetService("TweenService")

--- Config and assets
local EntityAsset = "rbxassetid://115255506640233"
local JumpscareImage = "rbxassetid://128068256827134"
local isFirstSpawn = true

--- Room colouring logic
local function makeCurrentRoomPurple()
    local Players = game:GetService("Players")
    local localPlayer = Players.LocalPlayer
    local character = localPlayer.Character or localPlayer.CharacterAdded:Wait()
    local hrp = character:WaitForChild("HumanoidRootPart")

    local TWEEN_INFO = TweenInfo.new(1.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local TARGET_COLOR = Color3.fromRGB(150, 0, 255) -- Purple

    local function getCurrentRoom()
        local workspaceRooms = workspace:FindFirstChild("CurrentRooms") or workspace:FindFirstChild("Rooms")
        if not workspaceRooms then return nil end
        
        local currentRoomValue = workspace:FindFirstChild("CurrentRoom")
        if currentRoomValue and workspaceRooms:FindFirstChild(tostring(currentRoomValue.Value)) then
            return workspaceRooms[tostring(currentRoomValue.Value)]
        end
        
        local closestRoom = nil
        local shortestDistance = math.huge
        
        for _, room in ipairs(workspaceRooms:GetChildren()) do
            local base = room:FindFirstChild("RoomStart") or room:FindFirstChild("PrimaryPart") or room:FindFirstChildWhichIsA("BasePart")
            if base then
                local distance = (hrp.Position - base.Position).Magnitude
                if distance < shortestDistance then
                    shortestDistance = distance
                    closestRoom = room
                end
            end
        end
        return closestRoom
    end

    local currentRoom = getCurrentRoom()

    if currentRoom then
        for _, obj in ipairs(currentRoom:GetDescendants()) do
            if obj:IsA("Model") and obj.Name == "LightStand" then
                for _, item in ipairs(obj:GetDescendants()) do
                    if item:IsA("Light") then
                        TweenService:Create(item, TWEEN_INFO, { Color = TARGET_COLOR }):Play()
                    elseif item:IsA("BasePart") then
                        if item.Name == "LightFixture" or item.Name == "Neon" or item.Material == Enum.Material.Neon then
                            item.Material = Enum.Material.Neon
                            TweenService:Create(item, TWEEN_INFO, { Color = TARGET_COLOR }):Play()
                        end
                    end
                end
            end
        end
    end
end

--- 2D jumpscare
local isKilling = false

local function runJumpscare(targetModel)
    if isKilling then return end
    isKilling = true

    local Players = game:GetService("Players")
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local char = player.Character

    local gui = Instance.new("ScreenGui")
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 999999
    gui.ResetOnSpawn = false
    gui.Parent = playerGui

    local flash = Instance.new("Frame")
    flash.Size = UDim2.new(1, 0, 1, 0)
    flash.BorderSizePixel = 0
    flash.BackgroundColor3 = Color3.new(0, 0, 0)
    flash.ZIndex = 10
    flash.Parent = gui

    local image = Instance.new("ImageLabel")
    image.AnchorPoint = Vector2.new(0.5, 0.5)
    image.Position = UDim2.new(0.5, 0, 0.5, 0)
    image.Size = UDim2.new(0, 300, 0, 420)
    image.BackgroundTransparency = 1
    image.Image = JumpscareImage
    image.ZIndex = 11
    image.Parent = gui

    local killSound = targetModel and targetModel:FindFirstChild("Kill", true)
    if killSound then
        local s = killSound:Clone()
        s.Parent = game:GetService("SoundService")
        s.Volume = 3
        s:Play()
        game:GetService("Debris"):AddItem(s, 5)
    end

    TweenService:Create(
        image,
        TweenInfo.new(1.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
        { Size = UDim2.new(0, 3500, 0, 3500) }
    ):Play()

    task.spawn(function()
        local duration = 1.2
        local start = os.clock()

        while os.clock() - start < duration do
            if math.random(1, 2) == 1 then
                flash.BackgroundColor3 = Color3.fromRGB(150, 0, 255)
            else
                flash.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            end

            image.Rotation = math.random(-5, 5)
            image.Position = UDim2.new(0.5, math.random(-25, 25), 0.5, math.random(-25, 25))
            task.wait(0.01)
        end

        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.Health = 0 end
        if char then char:BreakJoints() end

        gui:Destroy()
        isKilling = false
    end)
end

game.Players.LocalPlayer.CharacterAdded:Connect(function()
    isKilling = false
end)

--- Proximity detection loop
local activeFears = 0

local function startDetectionLoop()
    task.spawn(function()
        while activeFears > 0 do
            task.wait(0.05)

            if not isKilling then
                local player = game.Players.LocalPlayer
                local char = player.Character
                local root = char and char:FindFirstChild("HumanoidRootPart")

                local isHiding = player:GetAttribute("Hiding") == true
                    or (char and char:GetAttribute("Hiding") == true)
                    or (char and char:FindFirstChild("Hidden"))

                if root and not isHiding then
                    for _, v in ipairs(workspace:GetDescendants()) do
                        if v.Name == "RushNew" and v:IsA("BasePart") then
                            local dist = (root.Position - v.Position).Magnitude

                            if dist <= 50 then
                                local rayParams = RaycastParams.new()
                                rayParams.FilterDescendantsInstances = { char, v.Parent }
                                rayParams.FilterType = Enum.RaycastFilterType.Exclude

                                local ray = workspace:Raycast(
                                    v.Position,
                                    (root.Position - v.Position).Unit * dist,
                                    rayParams
                                )

                                if not ray then
                                    runJumpscare(v.Parent)
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end
    end)
end

--- Spawn cue and cam shake
local cue2 = Instance.new("Sound")
cue2.Parent = workspace
cue2.Name = "Spawn"
cue2.SoundId = "rbxassetid://5263560566"
cue2.Volume = 4.5
cue2.PlaybackSpeed = 0.8
cue2:Play()
game:GetService("Debris"):AddItem(cue2, 10)

task.spawn(function()
    local CameraShaker = require(game.ReplicatedStorage.CameraShaker)
    local camera = workspace.CurrentCamera
    local camShake = CameraShaker.new(Enum.RenderPriority.Camera.Value, function(shakeCf)
        camera.CFrame = camera.CFrame * shakeCf
    end)
    camShake:Start()
    camShake:ShakeOnce(10, 3, 0.1, 6, 2, 0.5)
end)

local screamConn
screamConn = workspace.DescendantAdded:Connect(function(des)
    if des:IsA("Sound") and des.Name == "Scream" and isFirstSpawn then
        task.wait()
        if des.Parent and des.Parent.Name == "RushNew" then
            des.Volume = 3
            des:Play()
        end
    end
end)

--- Entity factory helper
local function createFearEntity(name, isFinal)
    local entity = Spawner.createEntity({
        CustomName = name,
        Model = EntityAsset,
        Speed = 300,
        DelayTime = 2,
        HeightOffset = -3.5,
        CanKill = false,
        KillRange = 50,
        BackwardsMovement = false,
        BreakLights = true,
        FlickerLights = { false, 1 },
        Rebounding = {
            Enabled = true,
            Min = 1,
            Max = 1,
            Delay = 1,
        },
        CamShake = { false, { 3.5, 20, 0.1, 1 }, 100 },
        Jumpscare = { false },
    })

    if entity then
        entity.Debug.OnEntitySpawned = function()
            activeFears = activeFears + 1
            if activeFears == 1 then
                startDetectionLoop()
            end
        end

        entity.Debug.OnEntityDespawned = function()
            activeFears = math.max(0, activeFears - 1)

            if isFinal then
                if screamConn then screamConn:Disconnect() end
                print("Fear4 fully despawned")

                if not getgenv().FearAchievementExecuted then
                    getgenv().FearAchievementExecuted = true

                    loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()({
                        Title = "Bleeding Shadows",
                        Desc = "Behind every door, it gets closer.",
                        Reason = "Encounter Fear",
                        Image = "rbxassetid://116935563250287",
                    })
                end
            end
        end
    end

    return entity
end

local f1 = createFearEntity("Fear1", false)
local f2 = createFearEntity("Fear2", false)
local f3 = createFearEntity("Fear3", false)
local f4 = createFearEntity("Fear4", true)
---====== Sequential Room Spawning ======---
task.spawn(function()
-- ROOM 1
makeCurrentRoomPurple()
if f1 then task.spawn(Spawner.runEntity, f1) end
-- ROOM 2
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
isFirstSpawn = false
task.wait(2.5)
makeCurrentRoomPurple()
if f2 then task.spawn(Spawner.runEntity, f2) end
-- ROOM 3
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
task.wait(2.5)
makeCurrentRoomPurple()
if f3 then task.spawn(Spawner.runEntity, f3) end
-- ROOM 4
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
task.wait(2.5)
makeCurrentRoomPurple()
if f4 then task.spawn(Spawner.runEntity, f4) end
end)
end
end
end)

---====== B-60 ======---
task.spawn(function()
while true do
task.wait(math.random(500, 600))
--- Load spawner
local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Modified%20spawner.lua"))()

if workspace:FindFirstChild("SeekMovingNewClone") then return end

--- Config
local EntityName = "B-60"
local ModelAssetID = 110509069639175
local SoundFileName = "B60_HairJumpscare.mp3"
local KillSoundID = ""

if not isfile(SoundFileName) then
    local success, audioData = pcall(function()
        return game:HttpGet("https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/HAIR%20JUMPSCARE%20(1)%20(1).mp3")
    end)
    if success then
        writefile(SoundFileName, audioData)
    else
        warn("[B-60]: Failed to download custom sound file.")
    end
end

if isfile(SoundFileName) then
    KillSoundID = getcustomasset(SoundFileName)
else
    KillSoundID = "rbxassetid://132942725846535"
end

local FaceIDs = {
    "rbxassetid://136670659640633",
    "rbxassetid://75913829175947",
    "rbxassetid://104006131959186",
    "rbxassetid://127262133246945"
}

--- Preloading content
local ContentProvider = game:GetService("ContentProvider")
task.spawn(function()
    local assetsToPreload = {}
    for _, faceId in ipairs(FaceIDs) do
        local imgLabel = Instance.new("ImageLabel")
        imgLabel.Image = faceId
        table.insert(assetsToPreload, imgLabel)
    end
    pcall(function()
        ContentProvider:PreloadAsync(assetsToPreload)
    end)
end)

--- Logic functions
local function AwardB60Achievement()
    if not getgenv().B60AchievementExecuted then
        getgenv().B60AchievementExecuted = true

        loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()({
            Title = "Born From Static",
            Desc = "Its smile never changes..",
            Reason = "Encounter B-60",
            Image = "rbxassetid://132194738560810",
        })
    end
end

local function forceRedTint(targetColor, duration)
    local rooms = workspace:FindFirstChild("CurrentRooms")
    if not rooms then return end

    local originalColors = {}
    local lights = {}

    for _, room in pairs(rooms:GetChildren()) do
        for _, v in pairs(room:GetDescendants()) do
            if v:IsA("Light") then
                table.insert(lights, v)
                originalColors[v] = v.Color
                v.Color = targetColor
            end
        end
    end

    task.spawn(function()
        local start = tick()
        while tick() - start < duration do
            local elapsed = tick() - start
            local progress = elapsed / duration

            for _, light in ipairs(lights) do
                if light and light.Parent then
                    local orig = originalColors[light] or Color3.fromRGB(255, 255, 255)
                    light.Color = targetColor:Lerp(orig, progress)
                end
            end
            task.wait()
        end

        for _, light in ipairs(lights) do
            if light and light.Parent then
                light.Color = originalColors[light]
            end
        end
    end)
end

local function smoothEarthquake(duration, maxIntensity)
    local camera = workspace.CurrentCamera
    local start = tick()
    local connection

    connection = game:GetService("RunService").RenderStepped:Connect(function()
        local elapsed = tick() - start
        if elapsed >= duration then
            connection:Disconnect()
            return
        end

        local currentIntensity = maxIntensity * (1 - (elapsed / duration))

        camera.CFrame = camera.CFrame * CFrame.Angles(
            math.rad(math.random(-currentIntensity, currentIntensity) / 10),
            math.rad(math.random(-currentIntensity, currentIntensity) / 10),
            math.rad(math.random(-currentIntensity, currentIntensity) / 10)
        )
    end)
end

--- Jumpscare logic exracted from hardcore
local isKilling = false
local function runHardJumpscare()
    if isKilling then return end
    isKilling = true

    local player = game.Players.LocalPlayer
    local char = player.Character
    local gui = Instance.new("ScreenGui", player.PlayerGui)
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000

    local s = Instance.new("Sound", game:GetService("SoundService"))
    s.SoundId = KillSoundID
    s.Volume = 4
    s:Play()
    game:GetService("Debris"):AddItem(s, 6)

    local backgroundFrame = Instance.new("Frame", gui)
    backgroundFrame.Size = UDim2.new(1, 0, 1, 0)
    backgroundFrame.BackgroundColor3 = Color3.fromRGB(40, 0, 0)
    backgroundFrame.BorderSizePixel = 0
    backgroundFrame.BackgroundTransparency = 1

    local spamContainer = Instance.new("Frame", gui)
    spamContainer.Size = UDim2.new(1, 0, 1, 0)
    spamContainer.BackgroundTransparency = 1

    local phaseStart = tick()
    local spamDuration = 0.8

    while tick() - phaseStart < spamDuration do
        local elapsed = tick() - phaseStart
        local progress = elapsed / spamDuration

        local img = Instance.new("ImageLabel", spamContainer)
        img.BackgroundTransparency = 1
        img.Image = FaceIDs[math.random(1, #FaceIDs)]
        img.ImageColor3 = Color3.fromRGB(0, 0, 200)
        img.Size = UDim2.new(0.85, 0, 0.85, 0)
        img.AnchorPoint = Vector2.new(0.5, 0.5)
        img.Position = UDim2.new(0.5 + math.random(-20, 20) / 100, 0, 0.5 + math.random(-20, 20) / 100, 0)
        img.Rotation = math.random(-45, 45)

        backgroundFrame.BackgroundTransparency = math.max(0.3, 1 - progress)

        task.wait(0.04)
        img:Destroy()
    end

    spamContainer:Destroy()
    backgroundFrame.BackgroundTransparency = 0.3

    local finalFace = Instance.new("ImageLabel", gui)
    finalFace.Image = FaceIDs[math.random(1, #FaceIDs)]
    finalFace.ImageColor3 = Color3.fromRGB(220, 0, 0)
    finalFace.BackgroundTransparency = 1
    finalFace.ImageTransparency = 0
    finalFace.AnchorPoint = Vector2.new(0.5, 0.5)
    finalFace.Position = UDim2.new(0.5, 0, 0.5, 0)
    finalFace.Rotation = math.random(-60, 60)

    local duration = 2.0
    local zoomStart = tick()

    while tick() - zoomStart < duration do
        local elapsed = tick() - zoomStart
        local progress = elapsed / duration

        local size = 0.6 + (progress * 7.0)
        finalFace.Size = UDim2.new(size, 0, size, 0)

        if progress > 0.75 then
            local fadeProgress = (progress - 0.75) / 0.25
            finalFace.ImageTransparency = fadeProgress
            backgroundFrame.BackgroundTransparency = 0.3 + (fadeProgress * 0.7)
        else
            finalFace.ImageTransparency = 0
            backgroundFrame.BackgroundTransparency = 0.3
        end

        finalFace.Position = UDim2.new(0.5, math.random(-80, 80), 0.5, math.random(-80, 80))
        task.wait()
    end

    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.Health = 0 end
    if char then char:BreakJoints() end

    local ReSt = game:GetService("ReplicatedStorage")
    local gameStats = ReSt:FindFirstChild("GameStats")
    local playerStats = gameStats and gameStats:FindFirstChild("Player_" .. player.Name)
    local total = playerStats and playerStats:FindFirstChild("Total")
    local deathCause = total and total:FindFirstChild("DeathCause")
    if deathCause then
        deathCause.Value = EntityName
    end

    local entityInfo = ReSt:FindFirstChild("EntityInfo")
    local deathHint = entityInfo and entityInfo:FindFirstChild("DeathHint")
    if deathHint and firesignal then
        firesignal(deathHint.OnClientEvent, { "B-60 is fast. Hide and stay out of sight." }, "Blue")
    end

    task.wait(0.4)
    gui:Destroy()
    isKilling = false
end

game.Players.LocalPlayer.CharacterAdded:Connect(function()
    isKilling = false
end)

--- Create entity
local entity = Spawner.createEntity({
    CustomName = EntityName,
    Model = "rbxassetid://" .. tostring(ModelAssetID),
    Speed = 416.67,
    DelayTime = 4.5,
    HeightOffset = -3.5,
    CanKill = false,
    KillRange = 55,
    BackwardsMovement = false,
    BreakLights = true,
    FlickerLights = { true, 3 },
    Rebounding = {
        Enabled = true,
        Min = 5,
        Max = 5,
        Delay = 1.2,
    },
    CamShake = {
        true,
        { 5, 45, 0.1, 1 },
        150,
    },
    Jumpscare = { false },
    CustomDialog = { "B-60 is fast. Hide and stay out of sight." }
})

--- Callbacks and animations
local entityActive = false

entity.Debug.OnEntitySpawned = function()
    entityActive = true
    task.spawn(function()
        local eModel = workspace:WaitForChild(EntityName, 10)
        if eModel then
            local head = eModel:WaitForChild("Head", 5)
            local faceEmitter = head and head:FindFirstChild("Face")

            if faceEmitter and faceEmitter:IsA("ParticleEmitter") then
                local idx = 1
                while entityActive and eModel.Parent == workspace do
                    faceEmitter.Texture = FaceIDs[idx]
                    idx = (idx % #FaceIDs) + 1
                    task.wait(0.05)
                end
            end
        end
    end)
    task.spawn(function()
        while entityActive do
task.wait(0.05)
if not isKilling then
local player = game.Players.LocalPlayer
local char = player.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
local isHiding = player:GetAttribute("Hiding") == true
or (char and char:GetAttribute("Hiding") == true)
or (char and char:FindFirstChild("Hidden"))
local target = workspace:FindFirstChild(EntityName)
if root and target and not isHiding then
local entityPart = target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart")
if entityPart then
local dist = (root.Position - entityPart.Position).Magnitude
if dist < 55 then
local rayParams = RaycastParams.new()
rayParams.FilterDescendantsInstances = { char, target }
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local direction = (root.Position - entityPart.Position)
local rayResult = workspace:Raycast(entityPart.Position, direction, rayParams)
if not rayResult then
runHardJumpscare()
break
end
end
end
end
end
end
end)
end
entity.Debug.OnEntityDespawned = function()
entityActive = false
AwardB60Achievement()
forceRedTint(Color3.fromRGB(150, 0, 0), 8)
smoothEarthquake(8, 55)
end
forceRedTint(Color3.fromRGB(0, 0, 255), 4.5)
smoothEarthquake(4.5, 15)

--- Run entity
Spawner.runEntity(entity)
end
end)

---======= A-60 ======---
task.spawn(function()
local LatestRoom = game:GetService("ReplicatedStorage").GameData.LatestRoom
while true do
task.wait(300)
if LatestRoom.Value ~= 50 and LatestRoom.Value ~= 100 then
-- Services
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Load achievement giver
local achievementOk, achievementGiver = pcall(function()
    return loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()
end)

-- Helpers
local function makeSound(url, name)
    if not isfile(name .. ".mp3") then
        writefile(name .. ".mp3", game:HttpGet(url))
    end
    local sound = Instance.new("Sound")
    sound.SoundId = (getcustomasset or getsynasset)(name .. ".mp3")
    return sound
end

local function deathMessage(hints, cause)
    task.spawn(function()
        for _ = 1, 50 do
            task.wait()
            ReplicatedStorage.GameStats["Player_" .. LocalPlayer.Name].Total.DeathCause.Value = cause
            firesignal(ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, hints, "Blue")
        end
    end)
end

-- Jumpscare
local function playA60Jumpscare()
    getgenv().death = true

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "A60JumpscareGui"
    screenGui.IgnoreGuiInset = true
    screenGui.DisplayOrder = 999999
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local scareFace = Instance.new("ImageLabel")
    scareFace.Name = "JumpscareEnd"
    scareFace.BackgroundTransparency = 1
    scareFace.Position = UDim2.new(0.468, 0, 0.455, 0)
    scareFace.Size = UDim2.new(0.064, 0, 0.088, 0)
    scareFace.Image = "rbxassetid://0"
    scareFace.ImageColor3 = Color3.fromRGB(255, 0, 4)
    scareFace.Parent = screenGui

    local fullFrame = Instance.new("ImageLabel")
    fullFrame.Name = "Full"
    fullFrame.BackgroundTransparency = 1
    fullFrame.Position = UDim2.new(-0.061, 0, -0.224, 0)
    fullFrame.Size = UDim2.new(1.122, 0, 1.447, 0)
    fullFrame.Image = "rbxassetid://11151804223"
    fullFrame.ImageTransparency = 1
    fullFrame.Parent = screenGui

    local camShaker = require(ReplicatedStorage.CameraShaker).new(
        Enum.RenderPriority.Camera.Value,
        function(cf)
            Camera.CFrame = Camera.CFrame * cf
        end
    )
    camShaker:Start()

    local a60Model = workspace:FindFirstChild("A-60")
    local rushNew = a60Model and a60Model:FindFirstChild("RushNew")

    local a60Scare = nil
    local keepClose = true

    if rushNew then
        a60Scare = rushNew:Clone()
        a60Scare.Name = "A-60_SCARE"
        a60Scare.Parent = Camera

        for _, d in pairs(a60Scare:GetDescendants()) do
            if d:IsA("Sound") then d:Destroy() end
        end

        task.spawn(function()
            while a60Scare and a60Scare.Parent do
                local ids = a60Scare:FindFirstChild("IMAGEIDS")
                if ids then
                    local children = ids:GetChildren()
                    if #children > 0 then
                        local pick = children[math.random(1, #children)]
                        local main = a60Scare:FindFirstChild("Main")
                        local face = main and main:FindFirstChild("Face")
                        if face and pick:IsA("ImageLabel") then
                            face.Texture = pick.Image
                        end
                    end
                end
                task.wait(Random.new():NextNumber(0, 0.02))
            end
        end)

        local closeOffset = Vector3.new(0, -1.2, -5)
        task.spawn(function()
            while keepClose and a60Scare and a60Scare.Parent do
                RunService.RenderStepped:Wait()
                a60Scare.CFrame = a60Scare.CFrame:Lerp(
                    Camera.CFrame * CFrame.new(closeOffset), 0.8
                )
            end
            if a60Scare and a60Scare.Parent then
                TweenService:Create(a60Scare, TweenInfo.new(1), {
                    CFrame = Camera.CFrame * CFrame.new(Vector3.new(0, -1.2, 45)),
                }):Play()
            end
        end)
    end

    local scream = makeSound(
        "https://github.com/Kotyara19k-Doorsspawner/Random-files/blob/main/A60JumpscareOld.mp3?raw=true",
        "asixtyScareOmg"
    )
    scream.Parent = workspace
    scream.Volume = 6
    scream:Play()

    camShaker:ShakeOnce(25, 25, 0, 4, 90, 60)

    local cc = Instance.new("ColorCorrectionEffect", Lighting)
    TweenService:Create(cc, TweenInfo.new(0.5), {
        Brightness = 0.2,
        Contrast = 0.2,
        Saturation = -0.2,
        TintColor = Color3.fromRGB(255, 0, 4),
    }):Play()

    task.wait(0.5)
    keepClose = false

    if a60Scare then
        local main = a60Scare:FindFirstChild("Main")
        local face = main and main:FindFirstChild("Face")
        if face then
            scareFace.Image = face.Texture
        end
    end

    TweenService:Create(scareFace, TweenInfo.new(0.5), {
        Size = fullFrame.Size,
        Position = fullFrame.Position,
        Rotation = math.random(-20, 20),
    }):Play()

    TweenService:Create(cc, TweenInfo.new(10), {
        Brightness = 0,
        Contrast = 0,
        Saturation = 0,
        TintColor = Color3.fromRGB(255, 255, 255),
    }):Play()

    if replicatesignal then
        replicatesignal(LocalPlayer.Kill)
    else
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
        if hum then hum:TakeDamage(100) end
    end

    deathMessage({
        "You died to an enitity designated as A-60",
        "It can appear at any moment, a loud scream will anounce its presence",
        "When you hear it spawn you must stay out of its reach as soon as possible",
        "It knows exactly where you are so hiding in different places will not work..",
    }, "A-60")

    task.wait(0.5)
    TweenService:Create(scareFace, TweenInfo.new(0.5), { ImageTransparency = 1 }):Play()
    if a60Scare then Debris:AddItem(a60Scare, 1) end
    Debris:AddItem(screenGui, 2)
end

-- 4. Entity Creation using DripCapybara's Spawner
local function createA60()
    getgenv().death = false

    local Spawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Reviving-doors-hardcore/refs/heads/main/Modified%20spawner.lua"))()

    local entity = Spawner.createEntity({
        CustomName = "A-60",
        Model = "12797548771",
        Speed = 250,
        DelayTime = 3,
        HeightOffset = 0.5,
        CanKill = false, -- Yo, to whoever is reading this script the damage is false cause a seperate script handles that
        KillRange = 50,
        BreakLights = false,
        BackwardsMovement = false,
        FlickerLights = {
            false,
            4
        },
        Cycles = {
            true,
            2,
            3
        },
        CamShake = {
            true,
            {30, 30, 0.1, 1},
            50
        },
        Jumpscare = {
            false,
            {}
        },
        CustomDialog = {
            "You died to an entity designated as A-60",
            "It can appear at any moment, a loud scream will announce its presence",
            "When you hear it spawn you must stay out of its reach as soon as possible",
            "It knows exactly where you are so hiding in different places will not work.."
        }
    })

    local alive = true

    entity.Debug.OnEntitySpawned = function()
        local a60Model = workspace:WaitForChild("A-60", 5)
        local rushNew = a60Model and a60Model:FindFirstChild("RushNew")
        if not rushNew then return end

        local killed = false
        local function checkHit(character, range)
            if killed or getgenv().death then return end

            local hrp = character:FindFirstChild("HumanoidRootPart")
            if not hrp then return end

            local origin = rushNew.Position
            local dir = (hrp.Position - origin).Unit
            local hit = workspace:FindPartOnRay(Ray.new(origin, dir * range), rushNew)

            if hit and hit:IsDescendantOf(character) then
                killed = true

                if workspace:FindFirstChild("SeekMovingNewClone") then
                    return
                end

                for _, d in pairs(rushNew:GetDescendants()) do
                    if d:IsA("Sound") then d:Destroy() end
                end

                task.spawn(playA60Jumpscare)
                return true
            end
            return false
        end

        -- Hitbox / Hiding Loop
        task.spawn(function()
            while alive and not killed do
                task.wait(0.2)
                local char = LocalPlayer.Character
                if char and not char:GetAttribute("Hiding") then
                    checkHit(char, 50)
                end
            end
        end)

        -- Static Audio & IMAGEIDS Face Cycling Loop
        task.spawn(function()
            if rushNew:FindFirstChild("Static") then
                rushNew.Static:Play()
                rushNew.Static.Pitch = 1.6
            end
            while alive and rushNew and rushNew.Parent do
                local ids = rushNew:FindFirstChild("IMAGEIDS")
                if ids then
                    local children = ids:GetChildren()
                    if #children > 0 then
                        local pick = children[math.random(1, #children)]
                        local main = rushNew:FindFirstChild("Main")
                        local face = main and main:FindFirstChild("Face")
                        if face and pick:IsA("ImageLabel") then
                            face.Texture = pick.Image
                        end
                    end
                end
                task.wait(Random.new():NextNumber(0, 0.07))
            end
        end)
    end

    entity.Debug.OnEntityDespawned = function()
alive = false
local despawnSound = Instance.new("Sound")
despawnSound.SoundId = "rbxassetid://7757472223"
despawnSound.Pitch = 0.1
despawnSound.Volume = 10
despawnSound.Parent = workspace
despawnSound:Play()
Debris:AddItem(despawnSound, 25)
task.spawn(function()
while despawnSound.Playing do
task.wait(0.5)
local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildWhichIsA("Humanoid")
if hum and hum.Health == 0 then
despawnSound:Destroy()
end
end
end)
local despawnTint = Instance.new("ColorCorrectionEffect", Lighting)
despawnTint.Name = "Despawn"
despawnTint.TintColor = Color3.fromRGB(255, 0, 4)
despawnTint.Saturation = -0.7
despawnTint.Contrast = 0.2
TweenService:Create(despawnTint, TweenInfo.new(15), {
TintColor = Color3.fromRGB(255, 255, 255),
Saturation = 0,
Contrast = 0,
}):Play()
Debris:AddItem(despawnTint, 40)
TweenService:Create(despawnSound, TweenInfo.new(23), { Volume = 0 }):Play()
local camShaker = require(ReplicatedStorage.CameraShaker).new(
Enum.RenderPriority.Camera.Value,
function(cf)
Camera.CFrame = Camera.CFrame * cf
end
)
camShaker:Start()
camShaker:ShakeOnce(5, 45, 0.1, 20, 2, 20)
-- Display custom achievement if player survived
if getgenv().death ~= true and achievementOk and achievementGiver then
task.spawn(function()
achievementGiver({
Title = "Out of many rebounds",
Desc = "Might come back or not",
Reason = "Encounter and survive A-60",
Image = "rbxassetid://104901398523249"
})
end)
end
end
entity.Debug.OnEntityStartMoving = function()
print("[A60] Entity has started moving")
end
Spawner.runEntity(entity)
end
-- Run A-60
createA60()

-- END IT ONCE AND FOR ALL!
end
end
end)

---====== Attraction ======---
task.spawn(function()
while true do
task.wait(110)
game.ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
if _G.AttractionScriptRunning then 
    warn("Attraction script is already running!")
    return 
end
_G.AttractionScriptRunning = true

if _G.hasAttractionBadge == nil then
    _G.hasAttractionBadge = false
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local player = Players.LocalPlayer
local achievementGiver2 = loadstring(game:HttpGet("https://raw.githubusercontent.com/RegularVynixu/Utilities/main/Doors/Custom%20Achievements/Source.lua"))()
local entityModel = true
local latestRoomValue = game.ReplicatedStorage.GameData.LatestRoom.Value

if game.Workspace:FindFirstChild("SeekMovingNewClone")
or latestRoomValue == 50
or latestRoomValue == 100
or (latestRoomValue >= 90 and latestRoomValue <= 100) then
    entityModel = false
end

local success, assets = pcall(function()
    return game:GetObjects("rbxassetid://87299299596374")
end)

if not success or not assets or #assets == 0 or not assets[1] then
    warn("Attraction asset failed to load or index was nil")
    _G.AttractionScriptRunning = nil
    return
end

local root = assets[1]
local model = nil
if root:IsA("Model") then
    model = root
else
    for _, v in ipairs(root:GetDescendants()) do
        if v:IsA("Model") then
            model = v
            break
        end
    end
end

if not model then
    warn("No model found inside Attraction asset")
    _G.AttractionScriptRunning = nil
    return
end

model.Parent = workspace
model.Name = "Attraction"

local Attraction = workspace:WaitForChild("Attraction")
local GITHUB_SOUND_URL = "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/Video%20Project%204.mp3"

task.spawn(function()
    if writefile and getcustomasset then
        local fileName = "AttractionSpawn_Global.mp3"
        local soundSuccess, audioData = pcall(function() return game:HttpGet(GITHUB_SOUND_URL) end)
        
        if soundSuccess and audioData then
            writefile(fileName, audioData)
            
            local sound = Instance.new("Sound")
            sound.Name = "GlobalSpawnEffect"
            local assetId = getcustomasset(fileName)
            if not assetId:find("://") then
                assetId = "file://" .. fileName
            end
            sound.SoundId = assetId
            sound.Volume = 5
            sound.Looped = false 
            
            sound.Parent = SoundService
            sound:Play()
            
            sound.Ended:Connect(function()
                sound:Destroy()
            end)
        else
            warn("Failed to download sound data from GitHub URL.")
        end
    else
        warn("Executor environment lacks writefile or getcustomasset functions.")
    end
end)

local effects = Attraction:FindFirstChild("Effects")
if effects then
    local p2 = effects:FindFirstChild("PointLight2")
    if p2 then p2:Destroy() end

    local p1 = effects:FindFirstChild("PointLight")
    if p1 then
        p1.Range = 0
        TweenService:Create(p1, TweenInfo.new(3), {Range = 20}):Play()
    end
end

local part
for _, v in ipairs(Attraction:GetDescendants()) do
    if v:IsA("BasePart") then
        part = v
        break
    end
end

if not part then
    warn("Attraction has no BasePart")
    _G.AttractionScriptRunning = nil
    return
end

task.wait(1)
local rooms = workspace:WaitForChild("CurrentRooms"):GetChildren()
local lastRoom = rooms[#rooms - 1]

if lastRoom and lastRoom:FindFirstChild("Parts") and lastRoom.Parts:FindFirstChild("Floor") then
    part.CFrame = lastRoom.Parts.Floor.CFrame + Vector3.new(0, 6, 0)
end

local AttractionStatus = true

task.spawn(function()
    while AttractionStatus do
        task.wait(0.3)
        local char = player.Character
        local hum = char and char:FindFirstChild("Humanoid")
        local cam = workspace.CurrentCamera

        if hum and cam and part and part.Parent then
            local direction = (part.Position - cam.CFrame.Position).Unit
            local look = cam.CFrame.LookVector
            local dot = look:Dot(direction)

            if dot < 0.5 then
                hum:TakeDamage(5)
            end

            if hum.Health <= 0 then
                firesignal(
                    game.ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent,
                    {
                        "You died to who you call Attraction...",
                        "It likes attention",
                        "So try to look at it, or it will damage you",
                        "Good luck"
                    },
                    "Blue"
                )
                
                pcall(function()
                    game:GetService("ReplicatedStorage").GameStats["Player_" .. player.Name].Total.DeathCause.Value = "Attraction"
                end)
            end
        end
    end
end)

game.ReplicatedStorage.GameData.LatestRoom.Changed:Connect(function()
    AttractionStatus = false
    
    if not _G.hasAttractionBadge then
        _G.hasAttractionBadge = true
        if achievementGiver2 then
            task.spawn(function()
                achievementGiver2({
                    Title = "Fatal Addiction",
                    Desc = "It saw you first.",
                    Reason = "Encounter Attraction",
                    Image = "rbxassetid://140132127736774"
                })
            end)
        end
    end

    if workspace:FindFirstChild("Attraction") then
        workspace.Attraction:Destroy()
    end
    
    _G.AttractionScriptRunning = nil
end)
end
end)

---====== Demon screech ======---
task.spawn(function()
while true do
task.wait(math.random(25, 45))
--- Load screech spawner
local ScreechSpawner = loadstring(game:HttpGet("https://raw.githubusercontent.com/firerygames055/Random-stuff/refs/heads/main/Screech%20spawner.lua"))()

--- Create screech
local demonScreech = ScreechSpawner.createEntity({
    Model = "https://github.com/firerygames055/Random-stuff/raw/refs/heads/main/plamens%20hardcore/Demon%20screech.rbxm", -- or raw .rbxm URL
    Hurts = true,
    Damage = 40,
    WaitTime = 5,
    DeathCause = "Nightmare Screech",
    CustomDialog = {
        "You died to Nightmare Screech...",
        "It lurks in the shadows behind you.",
        "Look around immediately when you hear its whisper!"
    }
})

demonScreech.Debug.Spawned = function()
    local rawUrl = "https://github.com/reboundplayz/Doors-Fixed-Modes/raw/refs/heads/main/0617.MP3"
	local fileName = "Demonscreech warn.mp3"
	local audioData = game:HttpGet(rawUrl)
	writefile(fileName, audioData)
	local sound = Instance.new("Sound")
	sound.SoundId = getcustomasset(fileName)
	sound.Volume = 3
	sound.Parent = workspace
	sound:Play()
end

demonScreech.Debug.Looked = function()
    local screech = Instance.new("Sound")
    screech.Parent = workspace
    screech.Name = "Spawn"
    screech.SoundId = "rbxassetid://107138620327446"
    screech.Volume = 2
    screech.PlaybackSpeed = 1
    screech.Looped = false
    screech:Play()
end

demonScreech.Debug.TimeOut = function()
task.spawn(function()
    local bite = Instance.new("Sound")
    bite.Parent = workspace
    bite.Name = "Spawn"
    bite.SoundId = "rbxassetid://115721369332402"
    bite.Volume = 2
    bite.PlaybackSpeed = 1
    bite.Looped = false
    bite:Play()
end)
end

demonScreech.Debug.Despawned = function()
    print("Demon Screech despawned!")
end

--- Run screech
ScreechSpawner.Run(demonScreech)
end
end)

---====== Strip out all room lights at room 52 ======---
task.spawn(function()
	local lighting = game:GetService("Lighting")
	local replicatedStorage = game:GetService("ReplicatedStorage")
	local workspaceService = game:GetService("Workspace")

	local latestRoomValue = replicatedStorage:WaitForChild("GameData"):WaitForChild("LatestRoom")
	local darkDepthsActive = false

	local function applyDarknessLighting()
		lighting.FogColor = Color3.fromRGB(0, 0, 0)
		lighting.FogStart = 10
		lighting.FogEnd = 10000000
	end

	local function stripRoomLights(room)
		if not room then return end
		local assets = room:FindFirstChild("Assets")
		if not assets then return end

		for _, desc in pairs(assets:GetDescendants()) do
			if desc.Name == "Chandelier" or desc.Name == "LightStand" then
				desc:Destroy()
			end
		end
	end

	local function activateDarkness(roomNum)
		if roomNum < 52 then return end
		darkDepthsActive = true

		applyDarknessLighting()
		local room = workspaceService.CurrentRooms:FindFirstChild(tostring(roomNum))
		stripRoomLights(room)
	end

	-- Connect to room changes and check current room immediately
	latestRoomValue.Changed:Connect(activateDarkness)
	activateDarkness(latestRoomValue.Value)
end)
---====== Start dreads attack loop ONLY after door 52 UwU ======---
task.spawn(function()
local ReSt = game:GetService("ReplicatedStorage")
local gameData = ReSt:WaitForChild("GameData")
local latestRoom = gameData:WaitForChild("LatestRoom")

-- Wait until the player reaches Door 52 (or higher if executed late)
while latestRoom.Value < 52 do
    latestRoom.Changed:Wait()
end

print("[Nightmare Mode] Door 52 reached! Activating script...")

while true do
task.wait(185)
--- Prevent dread from spawning at door 100
local LatestRoom = game:GetService("ReplicatedStorage").GameData.LatestRoom
if LatestRoom.Value ~= 100 then

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local cameraShaker = require(game.ReplicatedStorage.CameraShaker)
local camera = workspace.CurrentCamera
local ShouldICrashThisShit = true

local camShake = cameraShaker.new(Enum.RenderPriority.Camera.Value, function(cf)
    camera.CFrame = camera.CFrame * cf
end)

local function GetGitSound(GithubSnd,SoundName)
    local url=GithubSnd
    if not isfile(SoundName..".mp3") then
        writefile(SoundName..".mp3", game:HttpGet(url))
    end
    local sound=Instance.new("Sound")
    sound.SoundId=(getcustomasset or getsynasset)(SoundName..".mp3")
    sound.Parent = workspace
    return sound
end

local function IsVisible()
    local Model = workspace.Dread:FindFirstChild("RushNew")
    if not Model then return false end

    local vec, found = workspace.CurrentCamera:WorldToViewportPoint(Model.Position)
    local onscreen = found and vec.Z > 0
    
    if not onscreen then return false end
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {Model}
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    
    local rayOrigin = workspace.CurrentCamera.CFrame.Position
    local rayDirection = (Model.Position - rayOrigin).Unit * (rayOrigin - Model.Position).Magnitude
    local raycastResult = workspace:Raycast(rayOrigin, rayDirection, raycastParams)
    if not raycastResult or raycastResult.Instance:IsDescendantOf(Players.LocalPlayer.Character) then
        return true
    end
    
    return false
end
local function hasModel(name)
    for _, descendant in ipairs(workspace:GetDescendants()) do
        if descendant.Name == name then
            return true
        end
    end
    return false
end
if not hasModel("SeekMovingNewClone") and not hasModel("FigureRig") and not hasModel("GrumbleRig") and not hasModel("TrueSeek") then
    ReplicatedStorage.GameData.LatestRoom.Changed:Wait()
    local LatestRoomValue = ReplicatedStorage.GameData.LatestRoom.Value
    local ReplicatedStorage = game:GetService("ReplicatedStorage")
    local Workspace = game:GetService("Workspace")
        
    local Rooms = Workspace.CurrentRooms[LatestRoomValue]
    local OGNodes = Rooms:FindFirstChild("PathfindNodes")

    if OGNodes then
        local NewNodes = OGNodes:Clone()
        NewNodes.Parent = Rooms
        NewNodes.Name = "Nodes"
    end

    local currentLoadedRoom = workspace.CurrentRooms[LatestRoomValue]
    local success, eyes = pcall(function()
        return game:GetObjects("rbxassetid://12797547314")[1]
    end)

    local nodes = currentLoadedRoom:FindFirstChild("Nodes") or currentLoadedRoom:FindFirstChild("PathfindNodes")
    local numChildren = #nodes:GetChildren()
    local num = math.floor(numChildren / 2)
    local targetNode = num == 0 and currentLoadedRoom:FindFirstChild("Base") or nodes:GetChildren()[num]

    eyes:PivotTo(targetNode.CFrame + Vector3.new(0, 3, 0))
    eyes.Parent = workspace
    camShake:Start()
    camShake:ShakeOnce(2,10,1,1)

    local Ambience_Dread = Instance.new("ColorCorrectionEffect")
    Ambience_Dread.Name = "Ambience_Dread"
    Ambience_Dread.Parent = Lighting

    TweenService:Create(Ambience_Dread, TweenInfo.new(2), {
        Brightness = 0.1,
        Contrast = 0.2,
        Saturation = -0.7
    }):Play()

    coroutine.wrap(function()
        local Dread = workspace:FindFirstChild("Dread")
        if not Dread then return end
        
        while true do
            if IsVisible() then
                Ambience_Dread.Enabled = false
                local maingame = require(game.Players.LocalPlayer.PlayerGui.MainUI.Initiator.Main_Game)
                maingame.stopcam = true
                
                local cam = workspace.CurrentCamera
                local ccf = cam.CFrame
                local player = Players.LocalPlayer
                local character = player and player.Character
                local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
                
                if humanoidRootPart then
                    local tweencam = TweenService:Create(cam, TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.In), {
                        CFrame = CFrame.lookAt(ccf.p, humanoidRootPart.Position)
                    })
                    tweencam:Play()
                    wait(0.15)
                    local c = GetGitSound("https://github.com/XAtomMaster339871/dkrsoilcfrkjghfhgrthngnrtuyghrtuhngur/blob/main/death.mp3?raw=true","i work at burging king")
                    c:Play()
                    tweencam:Pause()
                    
                    for _,v in pairs(workspace:GetDescendants()) do
                        if v.ClassName == "ParticleEmitter" then
                            v.TimeScale = 0
                        end
                    end
                    
                    wait(2)
                    Lighting.MainColorCorrection.Brightness = -1
                    Lighting.MainColorCorrection.Contrast = -4
                    Lighting.MainColorCorrection.Saturation = -1
                    
                    for _,v in pairs(Dread:GetDescendants()) do
                        if v.Name == "PointLight" then
                            v:Destroy()
                        end
                    end

                    camShake:Start()
                    camShake:ShakeOnce(10,100,0.1,1)
                    wait(1)
                    
                    maingame.stopcam = false
                    maingame.freemouse = false
                    wait(0.4)
                    if ShouldICrashThisShit == false then
                    loadstring(game:HttpGet(("https://raw.githubusercontent.com/ala22221/Entities/refs/heads/main/CrashingSexx.lua"),true))()
                        else
                            loadstring(game:HttpGet(("https://raw.githubusercontent.com/ala22221/Entities/refs/heads/main/HotSex.lua"),true))()
                        end
                    local player = Players.LocalPlayer
                    ReplicatedStorage.GameStats["Player_"..player.Name].Total.DeathCause.Value = "Dread"
                    firesignal(game.ReplicatedStorage.RemotesFolder.DeathHint.OnClientEvent, {
                        "You died to Dread...",
                        "Its presence is summoned when the clock hits 12...",
                        "Do not observe it! You may lose your sanity!"
                        },
                        "Blue")
                    break
                end
            end
            task.wait(0.5)
        end
    end)()

    coroutine.wrap(function()
        game:GetService("ReplicatedStorage").GameData.LatestRoom.Changed:Wait()
        task.wait()
        game:GetService("ReplicatedStorage").GameData.LatestRoom.Changed:Wait()
        task.wait()
        game:GetService("ReplicatedStorage").GameData.LatestRoom.Changed:Wait()
        
        local Dread = workspace:FindFirstChild("Dread")
        if Dread then
            Dread:Destroy()
            Ambience_Dread:Destroy()
        end
    end)()
end
end
end
end)
