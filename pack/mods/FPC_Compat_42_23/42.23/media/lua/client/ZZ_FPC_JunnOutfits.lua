-- Build 42.23 keeps the outfit file local. Junn's legacy second pass
-- calls getFileReader(nil), aborting MainScreen during character creation.
if not getActivatedMods():contains("JunnTattoo") then return end
require "OptionScreens/CharacterCreationMain"
require "JunnTattoo/CharacterCreation"

if CharacterCreationMain.savefile ~= nil or not GameFile.SAVED_OUTFITS then return end
local outfits = GameFile.SAVED_OUTFITS
local readOnce = false

-- Same v1 format as the game's writer. Only the first colon separates
-- the preset name: later colons belong to namespaced body locations.
function CharacterCreationMain.readSavedOutfitFile()
    local builds = {}
    local version
    local lines = outfits:lines()
    if lines then
        for _, line in iter(lines) do
            if string.sub(line, 1, 8) == "VERSION=" then
                version = tonumber(string.sub(line, 9))
            elseif version == 1 then
                local pos = string.find(line, ":", 1, true)
                if pos and pos > 1 and pos < #line then
                    builds[string.sub(line, 1, pos - 1)] = string.sub(line, pos + 1)
                end
            end
        end
    end
    if not readOnce then
        readOnce = true
        print("[FPC Junn] Read presets via GameFile.SAVED_OUTFITS")
    end
    return builds
end

Events.OnMainMenuEnter.Add(function()
    local menu = MainScreen and MainScreen.instance
    if readOnce and menu and menu.survivalOption and menu.onlineOption and menu.exitOption then
        print("[FPC Junn] Main menu created (solo, multiplayer, exit)")
    end
end)
