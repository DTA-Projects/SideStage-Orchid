-- Modern US daylight time for New York, Chicago, Denver and Los Angeles.
-- Use each city's standard clock for both transitions.
local zones = {'ET', 'CT', 'MT', 'PT'}

local function daylight(standard)
    local d = os.date('!*t', standard)
    if d.month == 3 then
        local sunday = d.day - d.wday + 1
        if sunday < 8 then return false end
        return sunday >= 15 or d.wday ~= 1 or d.hour >= 2
    elseif d.month == 11 then
        return d.day - d.wday + 1 < 1 or (d.wday == 1 and d.day <= 7 and d.hour < 1)
    end
    return d.month > 3 and d.month < 11
end

function Update()
    local now = os.time()
    for i, key in ipairs(zones) do
        local standard = now - (4 + i) * 3600
        local clock = standard + (daylight(standard) and 3600 or 0)
        SKIN:Bang('!SetOption', 'Read' .. key, 'Text', os.date('!%H:%M:%S', clock))
    end
    return now
end
