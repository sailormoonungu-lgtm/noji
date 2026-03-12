-- =============================================================================
-- MENTAHAN WIND UI (Template Siap Pakai)
-- by janoozy
-- =============================================================================

-- LOAD WIND UI (Link Resmi & Stabil)
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

-- =============================================================================
-- 1️⃣  KONFIGURASI DASAR
-- =============================================================================
WindUI.TransparencyValue = 0.2  -- Tingkat transparansi (0 = solid, 1 = full transparan)

-- Tambah tema kustom (opsional, bisa di-skip)
WindUI:AddTheme({
    Name = "N0ezyTheme",
    Accent = Color3.fromHex("#FF6B6B"),      -- Warna aksen utama
    Dialog = Color3.fromHex("#2C3E50"),       -- Background dialog
    Outline = Color3.fromHex("#4ECDC4"),      -- Warna outline
    Text = Color3.fromHex("#FFFFFF"),         -- Warna teks
    Placeholder = Color3.fromHex("#95A5A6"),  -- Warna placeholder
})

-- Set tema (pilih: "Dark", "Light", "Crimson", atau tema custom lo)
WindUI:SetTheme("Crimson")

-- =============================================================================
-- 2️⃣  BUAT WINDOW UTAMA
-- =============================================================================
local Window = WindUI:CreateWindow({
    Title = "N0ezyHub",                    -- Judul utama
    SubTitle = "by janoozy",                -- Subtitle / author
    Icon = "info",                          -- Icon dari Lucide Icons
    Folder = "N0ezyHubData",                 -- Folder penyimpanan data
    Size = UDim2.fromOffset(600, 500),       -- Ukuran window
    Acrylic = false,                         -- Efek blur (bisa bikin berat)
    Resizable = true,                         -- Bisa di-resize
    HasCloseButton = true,                    -- Ada tombol close
    MinimizeKey = Enum.KeyCode.F4,            -- Shortcut minimize
})

-- =============================================================================
-- 3️⃣  BUAT TAB-TAB
-- =============================================================================
local Tabs = {
    EmoteChanger = Window:Tab({ Title = "Emote Changer", Icon = "smile" }),
    Main = Window:Tab({ Title = "Main", Icon = "menu" }),
    Player = Window:Tab({ Title = "Player", Icon = "user" }),
    Esp = Window:Tab({ Title = "Visual", Icon = "eye" }),
    Settings = Window:Tab({ Title = "Settings", Icon = "settings" }),
}

-- =============================================================================
-- 4️⃣  SECTION & KOMPONEN (Contoh Lengkap)
-- =============================================================================

-- ─── TAB MAIN ──────────────────────────────────────────────────
Tabs.EmoteChanger:selection({ Title = "Visual emote changer"})

local player = game:GetService("Players").LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Events = ReplicatedStorage:WaitForChild("Events", 10)
local CharacterFolder = Events and Events:WaitForChild("Character", 10)
local EmoteRemote = CharacterFolder and CharacterFolder:WaitForChild("Emote", 10)
local PassCharacterInfo = CharacterFolder and CharacterFolder:WaitForChild("PassCharacterInfo", 10)

local remoteSignal = PassCharacterInfo and PassCharacterInfo.OnClientEvent
local currentTag = nil
local currentEmotes = table.create(12, "")
local selectEmotes = table.create(12, "")
local emoteEnabled = table.create(12, false)

local currentEmoteInputs = {}
local selectEmoteInputs = {}

local function readTagFromFolder(f)
    if not f then return nil end
    local a = f:GetAttribute("Tag")
    if a ~= nil then 
        return a 
    end
    local o = f:FindFirstChild("Tag")
    if o and o:IsA("ValueBase") then 
        return o.Value 
    end
    return nil
end

local function onRespawn()
    currentTag = nil
    pendingSlot = nil
    
    task.spawn(function()
        local startTime = tick()
        
        while tick() - startTime < 10 do
            if workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Players") then
                local pf = workspace.Game.Players:FindFirstChild(player.Name)
                if pf then
                    currentTag = readTagFromFolder(pf)
                    if currentTag then
                        local b = tonumber(currentTag)
                        if b and b >= 0 and b <= 255 then
                            break
                        else
                            currentTag = nil
                        end
                    end
                end
            end
            task.wait(0.5)
        end
    end)
end

local pendingSlot = nil
local blockOriginalEmote = false

local function fireSelect(slot)
    if not currentTag then return end
    
    local b = tonumber(currentTag)
    if not b or b < 0 or b > 255 then return end
    if not selectEmotes[slot] or selectEmotes[slot] == "" then return end
    
    local buf = buffer.create(2)
    buffer.writeu8(buf, 0, b)
    buffer.writeu8(buf, 1, 17)
    
    if remoteSignal then
        firesignal(remoteSignal, buf, {selectEmotes[slot]})
    end
end

if PassCharacterInfo and EmoteRemote then
    PassCharacterInfo.OnClientEvent:Connect(function(...)
        if not pendingSlot then return end
        local slot = pendingSlot
        pendingSlot = nil
        task.wait(0.1)
        fireSelect(slot)
    end)

    local success, oldNamecall = pcall(function()
        return hookmetamethod(game, "__namecall", function(self, ...)
            local m
            local ok, err = pcall(function()
                m = getnamecallmethod()
            end)
            if not ok then return nil end

            local args = {...}
            if m == "FireServer" and self == EmoteRemote and type(args[1]) == "string" then
                for i = 1, 12 do
                    if emoteEnabled[i] and currentEmotes[i] ~= "" and args[1] == currentEmotes[i] then
                        pendingSlot = i
                        blockOriginalEmote = true
                        task.spawn(function()
                            local ok2, err2 = pcall(function()
                                task.wait(0.1)
                                blockOriginalEmote = false
                                if pendingSlot == i then
                                    pendingSlot = nil
                                    fireSelect(i)
                                end
                            end)
                            if not ok2 then warn(err2) end
                        end)
                        if blockOriginalEmote then
                            return nil
                        end
                    end
                end
            end
            return oldNamecall(self, ...)
        end)
    end)

    if not success then        
        if EmoteChangerEmoteApply then
            EmoteChangerEmoteApply:Lock()
        end
        
        if EmoteChangerEmoteReset then
            EmoteChangerEmoteReset:Lock()
        end
        
        for i = 1, 12 do
            if currentEmoteInputs[i] and currentEmoteInputs[i].Lock then
                currentEmoteInputs[i]:Lock()
            end
            if selectEmoteInputs[i] and selectEmoteInputs[i].Lock then
                selectEmoteInputs[i]:Lock()
            end
        end
        
        Fluent:Notify({
            Title = "Executor Incompatible",
            Content = "Your executor is not supported. Some features have been disabled.",
            Duration = 5
        })
    end
    
    if player.Character then
        task.spawn(onRespawn)
    end
    
    player.CharacterAdded:Connect(function()
        task.wait(1)
        onRespawn()
    end)
    
    if workspace:FindFirstChild("Game") and workspace.Game:FindFirstChild("Players") then
        workspace.Game.Players.ChildAdded:Connect(function(child)
            if child.Name == player.Name then
                task.wait(0.5)
                onRespawn()
            end
        end)
        
        workspace.Game.Players.ChildRemoved:Connect(function(child)
            if child.Name == player.Name then
                currentTag = nil
                pendingSlot = nil
            end
        end)
    end
end

Tabs.EmoteChanger:Section({ Title = "Emote Changer", TextSize = 20 })
Tabs.EmoteChanger:Divider()

for i = 1, 12 do
   currentEmoteInputs[i] = Tabs.EmoteChanger:Input({
        Title = "Current Emote " .. i,
        Placeholder = "Enter current emote name",
        Value = currentEmotes[i],
        Callback = function(v) 
            currentEmotes[i] = v:gsub("%s+", "")
        end
    })
end

Tabs.EmoteChanger:Divider()

for i = 1, 12 do
   selectEmoteInputs[i] = Tabs.EmoteChanger:Input({
        Title = "Select Emote " .. i,
        Placeholder = "Enter select emote name",
        Value = selectEmotes[i],
        Callback = function(v) 
            selectEmotes[i] = v:gsub("%s+", "")
        end
    })
end

EmoteChangerEmoteOption = Tabs.EmoteChanger:Input({
    Title = "Emote Possible option",
    Desc = "Higher Value may Broke emote animation recommend Use 1-3",
    Placeholder = "1",
    Callback = function(v)
        local num = tonumber(v) or 1
        local Players = game:GetService("Players")
        local player = Players.LocalPlayer
        
        local currentNum = num
        
        local function setupCharacter(character)
            if character == player.Character then
                character:SetAttribute("EmoteNum", currentNum)
            end
        end
        
        local function monitorCharacter()
            while true do
                wait(1)
                local character = player.Character
                if character and character:GetAttribute("EmoteNum") ~= currentNum then
                    character:SetAttribute("EmoteNum", currentNum)
                end
            end
        end
        
        if player.Character then
            setupCharacter(player.Character)
        end
        
        player.CharacterAdded:Connect(function(character)
            wait(1)
            setupCharacter(character)
        end)
        
        spawn(monitorCharacter)
    end
})

EmoteChangerEmoteApply = Tabs.EmoteChanger:Button({
    Title="Apply Emote Mappings",
    Icon="check",
    Callback=function()
        local hasAnyEmote = false
        
        for i=1,12 do
            if currentEmotes[i] ~= "" or selectEmotes[i] ~= "" then
                hasAnyEmote = true
                break
            end
        end
        
        if not hasAnyEmote then
            Fluent:Notify({
                Title="Emote Changer",
                Content="Please enter your emote",
                Duration=3
            })
            return
        end
        
        local function normalizeEmoteName(name)
            return name:gsub("%s+", ""):lower()
        end
        
        local function isValidEmote(emoteName)
            if emoteName == "" then return false, "" end
            
            local normalizedInput = normalizeEmoteName(emoteName)
            local emotesFolder = game:GetService("ReplicatedStorage"):FindFirstChild("Items")
            if emotesFolder then
                emotesFolder = emotesFolder:FindFirstChild("Emotes")
                if emotesFolder then
                    for _, emoteModule in ipairs(emotesFolder:GetChildren()) do
                        if emoteModule:IsA("ModuleScript") then
                            local normalizedEmote = normalizeEmoteName(emoteModule.Name)
                            if normalizedEmote == normalizedInput then
                                return true, emoteModule.Name
                            end
                        end
                    end
                end
            end
            return false, ""
        end
        
        local sameEmoteSlots = {}
        local missingEmoteSlots = {}
        local invalidEmoteSlots = {}
        local successfulSlots = {}
        
        for i=1,12 do
            if currentEmotes[i] ~= "" and selectEmotes[i] ~= "" then
                local currentValid, currentActual = isValidEmote(currentEmotes[i])
                local selectValid, selectActual = isValidEmote(selectEmotes[i])
                
                if not currentValid and not selectValid then
                    table.insert(invalidEmoteSlots, {slot = i, currentInvalid = true, currentName = currentEmotes[i], selectInvalid = true, selectName = selectEmotes[i]})
                elseif not currentValid then
                    table.insert(invalidEmoteSlots, {slot = i, currentInvalid = true, currentName = currentEmotes[i], selectInvalid = false, selectName = selectEmotes[i]})
                elseif not selectValid then
                    table.insert(invalidEmoteSlots, {slot = i, currentInvalid = false, currentName = currentEmotes[i], selectInvalid = true, selectName = selectEmotes[i]})
                elseif currentActual:lower() == selectActual:lower() then
                    table.insert(sameEmoteSlots, i)
                else
                    table.insert(successfulSlots, {slot = i, current = currentActual, select = selectActual})
                end
            elseif currentEmotes[i] ~= "" or selectEmotes[i] ~= "" then
                table.insert(missingEmoteSlots, i)
            end
        end
        
        local message = ""
        
        if #successfulSlots > 0 then
            message = message .. "<font color='#00FF00'><stroke color='#000000' width='0.0001'>✓ Successfully applied emote on:</stroke></font>\n"
            for _, data in ipairs(successfulSlots) do
                message = message .. "<font color='#00FF00'><stroke color='#000000' width='0.0001'>Slot " .. data.slot .. " Emote: " .. data.current .. " → " .. data.select .. "</stroke></font>\n"
            end
            message = message .. "\n"
        end
        
        if #sameEmoteSlots > 0 then
            message = message .. "<font color='##ff0000'><stroke color='#FFFFFF' width='0.0001'>⚠️ Failed to apply emote on:</stroke></font>\n"
            for _, slot in ipairs(sameEmoteSlots) do
                message = message .. "<font color='##ff0000'><stroke color='#FFFFFF' width='0.0001'>Slot " .. slot .. " - Cannot change emote with the same name</stroke></font>\n"
            end
            message = message .. "\n"
        end
        
        if #invalidEmoteSlots > 0 then
            message = message .. "<font color='##ff0000'><stroke color='#FFFFFF' width='0.0001'>⚠️ Failed to apply emote on:</stroke></font>\n"
            for _, data in ipairs(invalidEmoteSlots) do
                message = message .. "<font color='##ff0000'><stroke color='#FFFFFF' width='0.0001'>Slot " .. data.slot .. " - "
                if data.currentInvalid and data.selectInvalid then
                    message = message .. "Invalid current emote: \"" .. data.currentName .. "\", Invalid select emote: \"" .. data.selectName .. "\"</stroke></font>\n"
                elseif data.currentInvalid then
                    message = message .. "Invalid current emote: \"" .. data.currentName .. "\", Select emote: \"" .. data.selectName .. "\"</stroke></font>\n"
                else
                    message = message .. "Current emote: \"" .. data.currentName .. "\", Invalid select emote: \"" .. data.selectName .. "\"</stroke></font>\n"
                end
            end
            message = message .. "\n"
        end
        
        if #missingEmoteSlots > 0 then
            message = message .. "<font color='##ff0000'><stroke color='#FFFFFF' width='0.0001'>⚠️ Failed to apply emote on:</stroke></font>\n"
            for _, slot in ipairs(missingEmoteSlots) do
                if currentEmotes[slot] == "" then
                    message = message .. "<font color='##ff0000'><stroke color='#FFFFFF' width='0.0001'>Slot " .. slot .. " - Current emote slot is missing text</stroke></font>\n"
                else
                    message = message .. "<font color='##ff0000'><stroke color='#FFFFFF' width='0.0001'>Slot " .. slot .. " - Select emote slot is missing text</stroke></font>\n"
                end
            end
        end
        
        for i=1,12 do
            local currentValid = isValidEmote(currentEmotes[i])
            local selectValid = isValidEmote(selectEmotes[i])
            emoteEnabled[i] = (currentValid and selectValid and currentEmotes[i]:lower() ~= selectEmotes[i]:lower())
        end
        
        Fluent:Notify({
            Title="Emote Changer",
            Content=message,
            Duration=8
        })
    end
})

EmoteChangerEmoteReset = Tabs.EmoteChanger:Button({
    Title = "Reset All Emotes",
    Icon = "trash-2",
    Callback = function()
        for i = 1, 12 do
            currentEmotes[i] = ""
            selectEmotes[i] = ""
            emoteEnabled[i] = false
            
            if currentEmoteInputs[i] and currentEmoteInputs[i].Set then
                currentEmoteInputs[i]:Set("")
            end
            if selectEmoteInputs[i] and selectEmoteInputs[i].Set then
                selectEmoteInputs[i]:Set("")
            end
        end
        
        Fluent:Notify({
            Title = "Emote Changer", 
            Content = "All emotes have been reset!"
        })
    end
})

Tabs.Main:Section({ Title = "Main Features", Icon = "zap" })

-- Toggle
Tabs.Main:Toggle({
    Title = "Enable Feature",
    Desc = "Aktifkan fitur utama",
    Value = false,  -- default
    Callback = function(state)
        print("Toggle state:", state)
        -- Logika lo di sini
    end
})

-- Slider
Tabs.Main:Slider({
    Title = "Walk Speed",
    Desc = "Atur kecepatan jalan",
    Min = 16,
    Max = 120,
    Default = 16,
    Callback = function(value)
        if game.Players.LocalPlayer.Character then
            game.Players.LocalPlayer.Character.Humanoid.WalkSpeed = value
        end
    end
})

-- Button
Tabs.Main:Button({
    Title = "Click Me!",
    Desc = "Tombol contoh",
    Callback = function()
        WindUI:Notify({
            Title = "Button Clicked",
            Content = "Tombol berhasil ditekan!",
            Duration = 3
        })
    end
})

-- ─── TAB PLAYER ────────────────────────────────────────────────
Tabs.Player:Section({ Title = "Player Info", Icon = "info" })

-- Paragraph (untuk info statis)
Tabs.Player:Paragraph({
    Title = "Username",
    Content = game.Players.LocalPlayer.Name
})

Tabs.Player:Paragraph({
    Title = "User ID",
    Content = tostring(game.Players.LocalPlayer.UserId)
})

-- ─── TAB VISUAL ────────────────────────────────────────────────
Tabs.Visual:Section({ Title = "Visual Settings", Icon = "palette" })

-- Color Picker
Tabs.Visual:ColorPicker({
    Title = "ESP Color",
    Desc = "Pilih warna ESP",
    Default = Color3.fromRGB(255, 0, 0),
    Callback = function(color)
        print("Color selected:", color)
        -- Logika ganti warna di sini
    end
})

-- Dropdown
Tabs.Visual:Dropdown({
    Title = "ESP Style",
    Desc = "Pilih tipe ESP",
    Values = { "Box", "Tracer", "Name Only", "Full" },
    Default = 1,  -- index ke-1 (Box)
    Callback = function(value)
        print("Selected:", value)
    end
})

-- Input Text
Tabs.Visual:Input({
    Title = "Custom Text",
    Desc = "Masukkan teks kustom",
    Placeholder = "type here...",
    Default = "",
    Callback = function(value)
        print("Input:", value)
    end
})

-- ─── TAB SETTINGS ──────────────────────────────────────────────
Tabs.Settings:Section({ Title = "Configuration", Icon = "settings" })

-- Keybind
Tabs.Settings:Keybind({
    Title = "Toggle GUI",
    Desc = "Shortcut untuk hide/show",
    Default = Enum.KeyCode.F4,
    Callback = function()
        -- Bisa panggil fungsi toggle bawaan atau custom
        WindUI:ToggleUI()
    end
})

-- Theme Switcher (opsional)
Tabs.Settings:Dropdown({
    Title = "Theme",
    Values = { "Dark", "Light", "Crimson", "N0ezyTheme" },
    Default = 1,
    Callback = function(theme)
        WindUI:SetTheme(theme)
    end
})

-- =============================================================================
-- 5️⃣  NOTIFIKASI SELAMAT DATANG
-- =============================================================================
WindUI:Notify({
    Title = "N0ezyHub Loaded!",
    Content = "Template WindUI siap digunakan. Tekan F4 untuk minimize.",
    Duration = 5
})

-- =============================================================================
-- 6️⃣  FUNGSI TAMBAHAN (Opsional)
-- =============================================================================

-- Auto-update health di tab Player (contoh loop sederhana)
spawn(function()
    while true do
        task.wait(1)
        if Tabs.Player and game.Players.LocalPlayer.Character then
            -- Update label health kalau ada
            -- (bisa ditambah label dinamis di sini)
        end
    end
end)

print("✅ Mentahan WindUI by janoozy siap!")
