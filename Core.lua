local addonName, addon = ...

addon.channels = {
    { key = "GUILD", label = "guild" },
    { key = "OFFICER", label = "officer" },
    { key = "PARTY", label = "party" },
    { key = "PARTY_LEADER", label = "partyLeader" },
    { key = "RAID", label = "raid" },
    { key = "RAID_LEADER", label = "raidLeader" },
    { key = "RAID_WARNING", label = "raidWarning" },
    { key = "INSTANCE_CHAT", label = "instance" },
    { key = "INSTANCE_CHAT_LEADER", label = "instanceLeader" },
    { key = "SAY", label = "say" },
    { key = "YELL", label = "yell" },
    { key = "EMOTE", label = "emote" },
    { key = "WHISPER", label = "whisper" },
}
for index = 1, 20 do
    addon.channels[#addon.channels + 1] = {
        key = "CHANNEL" .. index, label = "channel", number = index,
    }
end

local allowedAudio = {
    Master = true, SFX = true, Music = true, Ambience = true, Dialog = true,
}

local function copySettings(source)
    return {
        sound = source.sound == true,
        flash = source.flash == true,
        soundKey = type(source.soundKey) == "string" and source.soundKey or "TELL_MESSAGE",
    }
end

local function normalizeSettings(entry, defaultEnabled)
    if type(entry) ~= "table" then entry = {} end
    if type(entry.sound) ~= "boolean" then entry.sound = defaultEnabled end
    if type(entry.flash) ~= "boolean" then entry.flash = defaultEnabled end
    if type(entry.soundKey) ~= "string" then entry.soundKey = "TELL_MESSAGE" end
    return entry
end

local function channelNameWithoutIndex(name)
    if type(name) ~= "string" or name == "" then return nil end
    return (name:gsub("^%d+%.%s*", ""))
end

local function channelProfileKey(baseName)
    if type(baseName) ~= "string" or baseName == "" then return nil end
    return "CHANNEL_NAME:" .. baseName
end

local function getChannelBaseName(index)
    local _, name = GetChannelName(index)
    return channelNameWithoutIndex(name)
end

local function getChannelSettings(index, baseName)
    local numericKey = "CHANNEL" .. index
    local numericSettings = addon.db.channels[numericKey]
    local profileKey = channelProfileKey(baseName or getChannelBaseName(index))
    if not profileKey then return numericSettings, numericKey end

    local profile = addon.db.channelProfiles[profileKey]
    if type(profile) ~= "table" then
        profile = copySettings(numericSettings)
        addon.db.channelProfiles[profileKey] = profile
    else
        profile = normalizeSettings(profile, false)
        addon.db.channelProfiles[profileKey] = profile
    end
    return profile, profileKey
end

local function bindChannel(index, baseName)
    local settings, profileKey = getChannelSettings(index, baseName)
    return settings, profileKey, baseName or getChannelBaseName(index)
end

local events = {}
for _, channel in ipairs(addon.channels) do
    if not channel.number then
        events["CHAT_MSG_" .. channel.key] = channel.key
    end
end
events.CHAT_MSG_TEXT_EMOTE = "EMOTE"
events.CHAT_MSG_CHANNEL = "CHANNEL"

local function initializeDB()
    if type(GuildPingDB) ~= "table" then GuildPingDB = {} end
    local db = GuildPingDB
    if type(db.ignoreSelf) ~= "boolean" then db.ignoreSelf = true end
    if type(db.interval) ~= "number" or db.interval ~= db.interval
        or db.interval < 0 or db.interval > 60 then
        db.interval = 1
    end
    if not allowedAudio[db.audio] then db.audio = "Master" end
    if type(db.channels) ~= "table" then db.channels = {} end
    if type(db.channelProfiles) ~= "table" then db.channelProfiles = {} end
    for _, channel in ipairs(addon.channels) do
        local enabledByDefault = channel.key == "GUILD" or channel.key == "OFFICER"
        db.channels[channel.key] = normalizeSettings(db.channels[channel.key], enabledByDefault)
    end
    addon.db = db
    for index = 1, 20 do
        local baseName = getChannelBaseName(index)
        if baseName then getChannelSettings(index, baseName) end
    end
end

local function setFlash(info, enabled)
    if info then
        info.flashTab = enabled
        info.flashTabOnGeneral = enabled
    end
end

function addon.ApplyFlash(key)
    local enabled
    if type(key) == "number" then
        local settings = bindChannel(key)
        enabled = settings.flash
        setFlash(ChatTypeInfo["CHANNEL" .. key], enabled)
    else
        enabled = addon.db.channels[key].flash
        setFlash(ChatTypeInfo[key], enabled)
    end
    if key == "EMOTE" then
        setFlash(ChatTypeInfo.TEXT_EMOTE, enabled)
    end
end

function addon.GetChannelSettings(index)
    return bindChannel(index)
end

function addon.GetChannelLabel(index, fallback)
    return getChannelBaseName(index) or fallback:format(index)
end

local function isOwnMessage(guid)
    -- El GUID puede ser secreto durante el bloqueo de chat.
    local ok, result = pcall(function()
        local playerGUID = UnitGUID("player")
        if issecretvalue(guid) or issecretvalue(playerGUID) then return false end
        if guid ~= nil and guid ~= "" and guid == playerGUID then return true end
        return false
    end)
    return ok and result == true
end

local lastSound
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, ...)
    if event == "ADDON_LOADED" then
        if ... ~= addonName then return end
        initializeDB()
        for _, channel in ipairs(addon.channels) do
            if channel.number then
                addon.ApplyFlash(channel.number)
            else
                addon.ApplyFlash(channel.key)
            end
        end

        -- Forever solo usa flashTab para susurros; extenderlo a los demás tipos.
        hooksecurefunc(ChatFrameUtil, "FlashTabIfNotShown", function(chatFrame, info, chatType)
            if chatType == "WHISPER" or chatType == "BN_WHISPER" then return end
            if not events["CHAT_MSG_" .. chatType] then return end
            if info and info.flashTab and not chatFrame:IsShown() then
                pcall(FCF_StartAlertFlash, chatFrame)
            end
        end)

        for chatEvent in pairs(events) do self:RegisterEvent(chatEvent) end
        addon.InitializeOptions()
        self:UnregisterEvent("ADDON_LOADED")
        return
    end

    local key = events[event]
    local settings
    if key == "CHANNEL" then
        -- El índice de canal es NeverSecret en el payload de CHAT_MSG_CHANNEL.
        local index = select(8, ...)
        if type(index) ~= "number" or index < 1 or index > 20 or index % 1 ~= 0 then return end
        local baseName = select(9, ...)
        settings = bindChannel(index, baseName)
        addon.ApplyFlash(index)
        key = "CHANNEL" .. index
    else
        settings = addon.db.channels[key]
    end
    if not settings then return end
    if not settings.sound then return end
    if addon.db.ignoreSelf and isOwnMessage(select(12, ...)) then return end
    local now = GetTime()
    if lastSound and now - lastSound < addon.db.interval then return end
    if addon.PlaySound(settings.soundKey, addon.db.audio) then lastSound = now end
end)
