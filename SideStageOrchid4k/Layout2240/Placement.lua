-- Coordinates are physical pixels relative to the selected UHD monitor.
local panels = {
    {'Football',        0, 1520},
    {'Hardware',        0, 1620},
    {'Music',           0, 1720},
    {'Mixer',        1248, 1720},
    {'ClockWeather', 2240, 1800}
}

function align(display, dpi, width, height)
    if width ~= 3840 or height ~= 2160 or dpi <= 0 then
        SKIN:Bang('!SetOption', 'Action1', 'Text', '  Move setup to a 3840 x 2160 display and retry')
        return
    end
    -- Only reposition loaded panels. Leave other skins and variants alone.
    for _, panel in ipairs(panels) do
        local config = 'SideStageOrchid4k\\' .. panel[1]
        local x = math.floor(panel[2] / dpi + 0.5)
        local y = math.floor(panel[3] / dpi + 0.5)
        SKIN:Bang('!SetZoomFactor', tostring(1 / dpi), config)
        SKIN:Bang('!SetWindowPosition', x .. '@' .. display, tostring(y), '0', '0', config)
    end
    SKIN:Bang('!SetOption', 'Action1', 'Text', '  Align loaded widgets on this display')
end
