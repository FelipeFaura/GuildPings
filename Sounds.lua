local _, addon = ...

addon.soundDefinitions = {
    { key = "TELL_MESSAGE", en = "Whisper", es = "Susurro" },
    { key = "READY_CHECK", en = "Ready check", es = "Comprobación de banda" },
    { key = "MAP_PING", en = "Map ping", es = "Señal del mapa" },
    { key = "IG_QUEST_LIST_OPEN", en = "Quest log", es = "Registro de misiones" },
    { key = "AUCTION_WINDOW_OPEN", en = "Auction house", es = "Casa de subastas" },
}

function addon.GetSounds()
    local available = {}
    local spanish = GetLocale():sub(1, 2) == "es"
    for _, sound in ipairs(addon.soundDefinitions) do
        if SOUNDKIT and type(SOUNDKIT[sound.key]) == "number" then
            available[#available + 1] = {
                key = sound.key,
                name = spanish and sound.es or sound.en,
            }
        end
    end
    return available
end

function addon.PlaySound(key, channel)
    local id = SOUNDKIT and SOUNDKIT[key]
    if type(id) == "number" then
        return PlaySound(id, channel)
    end
end
