-- ==UserScript==
-- @name         kde-nightlight-toggle
-- @version      0.1
-- @description  Disables night light on specific displays
-- @author       Rosalie
-- @license      GPL3
-- @downloadURL  https://github.com/Rosalie241/mpv-scripts
-- ==/UserScript==

local options = {
    -- output display name
    display_name = 'HDMI-A-1'
}

local function toggle_nightlight(current_required_state)
    local get_state_cmd = { 'qdbus', 'org.kde.KWin', '/org/kde/KWin/NightLight', 'inhibited' }
    local toggle_cmd = { 'qdbus', 'org.kde.kglobalaccel', '/component/kwin', 'invokeShortcut', 'Toggle Night Color' }

    local res = mp.command_native{name="subprocess", args=get_state_cmd, capture_stdout=true, playback_only = false}
    if res.status == 0 and res.stdout == (tostring(current_required_state) .. '\n') then
        mp.command_native{name="subprocess", args=toggle_cmd, capture_stdout=true, playback_only = false}
    end
end

local function on_start()
    -- disable night light when the current output matches and the night light is enabled
    local get_display_cmd = { 'qdbus', 'org.kde.KWin', '/KWin', 'activeOutputName' }
    local res = mp.command_native{name="subprocess", args=get_display_cmd, capture_stdout=true, playback_only = false}
    if res.status == 0 and res.stdout == (options.display_name .. '\n') then
        toggle_nightlight(false)
    end
end

local function on_shutdown()
    -- enable night light when night light is disabled
    toggle_nightlight(true)
end

mp.register_event("start-file", on_start)
mp.register_event("shutdown", on_shutdown)
