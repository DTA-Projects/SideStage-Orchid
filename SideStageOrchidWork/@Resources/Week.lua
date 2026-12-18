local lastDay
function Update()
    local date = os.date('*t')
    local key = date.year * 1000 + date.yday
    if key == lastDay then return 0 end
    lastDay = key
    local today = (date.wday + 5) % 7
    date.hour, date.min, date.sec, date.isdst = 12, 0, 0, nil
    local monday = os.time(date) - today * 86400
    local sunday = monday + 6 * 86400
    local format = os.date('%Y', monday) == os.date('%Y', sunday) and '%b %d' or '%b %d, %Y'
    SKIN:Bang('!SetOption', 'Month', 'Text', os.date(format, monday) .. '   -   ' .. os.date('%b %d, %Y', sunday))
    for i = 0, 6 do
        local id = 'Num' .. i
        SKIN:Bang('!SetOption', id, 'Text', os.date('%d', monday + i * 86400))
        SKIN:Bang('!SetOption', id, 'FontColor', i == today and '255,119,183' or '255,242,250')
        SKIN:Bang('!SetOption', id, 'SolidColor', i == today and '49,27,43' or '0,0,0,1')
    end
    return 0
end
