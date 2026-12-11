-- ScannerHandler activation speech. "map mode" is the landmark spoken when
-- the map becomes live again; at in-game boot it must follow the boot line
-- rather than cut it off, and only that first activation is affected.

local T = require("support")
local M = {}

local spoken

local function setup()
    dofile("src/dlc/UI/Shared/CivVAccess_TextFilter.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_SpeechPipeline.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_Text.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_HandlerStack.lua")
    dofile("src/dlc/UI/InGame/CivVAccess_ScannerCore.lua")
    dofile("src/dlc/UI/InGame/CivVAccess_ScannerSnap.lua")
    dofile("src/dlc/UI/Shared/CivVAccess_TypeAheadSearch.lua")
    dofile("src/dlc/UI/InGame/CivVAccess_ScannerSearch.lua")
    dofile("src/dlc/UI/InGame/CivVAccess_HexGeom.lua")
    dofile("src/dlc/UI/InGame/CivVAccess_ScannerNav.lua")
    dofile("src/dlc/UI/InGame/CivVAccess_ScannerHandler.lua")
    HandlerStack._reset()
    SpeechPipeline._reset()
    spoken = T.captureSpeech()
end

-- onActivate recenters the camera through Cursor, which needs the live map.
-- Swap in a no-op for the case and put the real global back after it.
local function withCursor(fn)
    local prior = Cursor
    Cursor = { recenterAfterScreen = function() end }
    local ok, err = pcall(fn)
    Cursor = prior
    if not ok then
        error(err, 0)
    end
end

function M.test_boot_activation_follows_the_boot_line()
    setup()
    withCursor(function()
        T.pressKey()
        SpeechPipeline.speak("loaded in-game")
        local scanner = ScannerHandler.create()
        scanner.mapModeKind = SpeechPipeline.MORE
        HandlerStack.insertAt(scanner, 1)
        T.eq(#spoken, 2)
        T.eq(spoken[2].interrupt, false, "map mode queues behind the boot line")
    end)
end

function M.test_override_applies_to_one_activation_only()
    setup()
    withCursor(function()
        local scanner = ScannerHandler.create()
        scanner.mapModeKind = SpeechPipeline.MORE
        HandlerStack.insertAt(scanner, 1)
        -- Esc closes a screen above the map: that answer interrupts as usual.
        T.pressKey()
        scanner.onActivate(scanner)
        T.eq(spoken[#spoken].interrupt, true)
    end)
end

return M
