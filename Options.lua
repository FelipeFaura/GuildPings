local _, addon = ...

local translations = {
    en = {
        title = "GuildPing", global = "General", ignoreSelf = "Ignore my own messages (sound)",
        interval = "Minimum sound interval (seconds, 0–60)", audio = "Audio channel",
        channels = "Chat types", sound = "Sound", flash = "Flash", selected = "Selected sound",
        test = "Test", unavailable = "Select a sound", guild = "Guild",
        officer = "Officer", party = "Party", partyLeader = "Party leader", raid = "Raid",
        raidLeader = "Raid leader", raidWarning = "Raid warning", instance = "Instance chat",
        instanceLeader = "Instance leader", say = "Say", yell = "Yell", emote = "Emote",
        whisper = "Whisper", channel = "Channel %d",
        flashNote = "Flashing follows the chat window settings and cannot filter your own messages.",
    },
    es = {
        title = "GuildPing", global = "General", ignoreSelf = "Ignorar mis mensajes (sonido)",
        interval = "Intervalo mínimo entre sonidos (segundos, 0–60)", audio = "Canal de audio",
        channels = "Tipos de chat", sound = "Sonido", flash = "Parpadeo", selected = "Sonido elegido",
        test = "Probar", unavailable = "Elige un sonido", guild = "Hermandad",
        officer = "Oficiales", party = "Grupo", partyLeader = "Líder de grupo", raid = "Banda",
        raidLeader = "Líder de banda", raidWarning = "Aviso de banda", instance = "Chat de instancia",
        instanceLeader = "Líder de instancia", say = "Decir", yell = "Gritar", emote = "Emote",
        whisper = "Susurro", channel = "Canal %d",
        flashNote = "El parpadeo depende de las ventanas de chat y no filtra tus propios mensajes.",
    },
}

local L = translations[GetLocale():sub(1, 2) == "es" and "es" or "en"]

local function label(parent, text, x, y, width, font)
    local value = parent:CreateFontString(nil, "ARTWORK", font or "GameFontNormal")
    value:SetPoint("TOPLEFT", x, y)
    value:SetWidth(width)
    value:SetJustifyH("LEFT")
    value:SetText(text)
    return value
end

local function checkbox(parent, x, y, checked, onClick)
    local button = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    button:SetSize(26, 26)
    button:SetPoint("TOPLEFT", x, y)
    button:SetChecked(checked)
    button:SetScript("OnClick", function(self) onClick(not not self:GetChecked()) end)
    return button
end

local function dropdown(parent, x, y, width, items, getValue, setValue, emptyText)
    local menu = CreateFrame("DropdownButton", nil, parent, "WowStyle1DropdownTemplate")
    menu:SetPoint("TOPLEFT", x, y)
    menu:SetSize(width, 26)
    menu:SetDefaultText(emptyText or "")
    menu:SetupMenu(function(_, root)
        for _, item in ipairs(items) do
            root:CreateRadio(item.name, function(key) return getValue() == key end,
                function(key) setValue(key) end, item.key)
        end
    end)
    return menu
end

function addon.InitializeOptions()
    local panel = CreateFrame("Frame")
    local scroll = CreateFrame("ScrollFrame", nil, panel, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 6, -6)
    scroll:SetPoint("BOTTOMRIGHT", -28, 6)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(535, 300 + #addon.channels * 38)
    scroll:SetScrollChild(content)

    label(content, L.title, 16, -12, 400, "GameFontNormalLarge")
    label(content, L.global, 16, -44, 400, "GameFontNormalLarge")
    checkbox(content, 12, -68, addon.db.ignoreSelf, function(value) addon.db.ignoreSelf = value end)
    label(content, L.ignoreSelf, 42, -74, 480)

    label(content, L.interval, 16, -110, 340)
    local interval = CreateFrame("EditBox", nil, content, "InputBoxTemplate")
    interval:SetSize(60, 24)
    interval:SetPoint("TOPLEFT", 365, -104)
    interval:SetAutoFocus(false)
    interval:SetMaxLetters(6)
    interval:SetText(tostring(addon.db.interval))
    local function saveInterval(self)
        local value = tonumber(self:GetText())
        if value and value == value and value >= 0 and value <= 60 then
            addon.db.interval = value
        end
        self:SetText(tostring(addon.db.interval))
    end
    interval:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    interval:SetScript("OnEscapePressed", function(self)
        self:SetText(tostring(addon.db.interval))
        self:ClearFocus()
    end)
    interval:SetScript("OnEditFocusLost", saveInterval)

    label(content, L.audio, 16, -146, 180)
    local audio = {}
    for _, key in ipairs({ "Master", "SFX", "Music", "Ambience", "Dialog" }) do
        audio[#audio + 1] = { key = key, name = key }
    end
    dropdown(content, 190, -140, 180, audio, function() return addon.db.audio end,
        function(value) addon.db.audio = value end)

    label(content, L.channels, 16, -182, 400, "GameFontNormalLarge")
    label(content, L.flashNote, 16, -205, 500, "GameFontHighlightSmall")
    label(content, L.sound, 175, -237, 55, "GameFontHighlightSmall")
    label(content, L.flash, 225, -237, 65, "GameFontHighlightSmall")
    label(content, L.selected, 293, -237, 160, "GameFontHighlightSmall")

    local sounds = addon.GetSounds()
    local channelRows = {}
    for index, channel in ipairs(addon.channels) do
        local function getEntry()
            return channel.number and addon.GetChannelSettings(channel.number)
                or addon.db.channels[channel.key]
        end
        local y = -259 - (index - 1) * 38
        local channelName = channel.number
            and addon.GetChannelLabel(channel.number, L[channel.label])
            or L[channel.label]
        local nameLabel = label(content, channelName, 16, y - 6, 155, "GameFontHighlight")
        local soundCheckbox = checkbox(content, 180, y, getEntry().sound, function(value)
            getEntry().sound = value
        end)
        local flashCheckbox = checkbox(content, 230, y, getEntry().flash, function(value)
            getEntry().flash = value
            addon.ApplyFlash(channel.number or channel.key)
        end)
        local soundDropdown = dropdown(content, 290, y, 155, sounds, function() return getEntry().soundKey end,
            function(value) getEntry().soundKey = value end, L.unavailable)
        local test = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
        test:SetSize(65, 24)
        test:SetPoint("TOPLEFT", 455, y)
        test:SetText(L.test)
        test:SetScript("OnClick", function() addon.PlaySound(getEntry().soundKey, addon.db.audio) end)
        if channel.number then
            channelRows[#channelRows + 1] = {
                number = channel.number, name = nameLabel, sound = soundCheckbox,
                flash = flashCheckbox, dropdown = soundDropdown,
            }
        end
    end

    local function refreshChannels()
        for _, row in ipairs(channelRows) do
            local entry = addon.GetChannelSettings(row.number)
            row.name:SetText(addon.GetChannelLabel(row.number, L.channel))
            row.sound:SetChecked(entry.sound)
            row.flash:SetChecked(entry.flash)
            if row.dropdown:IsShown() then row.dropdown:GenerateMenu() end
        end
    end
    panel:RegisterEvent("CHANNEL_UI_UPDATE")
    panel:SetScript("OnEvent", refreshChannels)
    panel:SetScript("OnShow", refreshChannels)

    local category = Settings.RegisterCanvasLayoutCategory(panel, L.title)
    Settings.RegisterAddOnCategory(category)
    SLASH_GUILDPING1 = "/guildping"
    SlashCmdList.GUILDPING = function() Settings.OpenToCategory(category:GetID()) end
end
