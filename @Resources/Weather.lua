-- Weather.lua —— 天气 + 城市切换（地理编码）
local ICONS = {
    [0] = '晴', [1] = '少云', [2] = '多云', [3] = '阴',
    [45] = '雾', [48] = '雾凇', [51] = '毛毛雨', [53] = '毛毛雨', [55] = '毛毛雨',
    [56] = '冻毛毛雨', [57] = '冻毛毛雨', [61] = '小雨', [63] = '中雨', [65] = '大雨',
    [66] = '冻雨', [67] = '冻雨', [71] = '小雪', [73] = '中雪', [75] = '大雪', [77] = '米雪',
    [80] = '阵雨', [81] = '阵雨', [82] = '强阵雨', [85] = '阵雪', [86] = '强阵雪',
    [95] = '雷暴', [96] = '雷暴冰雹', [99] = '雷暴冰雹'
}
local WICON = {
    [0] = 'sunny', [1] = 'partly_cloudy', [2] = 'mostly_cloudy', [3] = 'overcast',
    [45] = 'fog', [48] = 'rime', [51] = 'drizzle', [53] = 'drizzle', [55] = 'drizzle',
    [56] = 'freezing_drizzle', [57] = 'freezing_drizzle',
    [61] = 'light_rain', [63] = 'moderate_rain', [65] = 'heavy_rain',
    [66] = 'freezing_rain', [67] = 'freezing_rain',
    [71] = 'light_snow', [73] = 'moderate_snow', [75] = 'heavy_snow', [77] = 'snow_grains',
    [80] = 'showers', [81] = 'showers', [82] = 'heavy_showers',
    [85] = 'snow_showers', [86] = 'heavy_snow_showers',
    [95] = 'thunderstorm', [96] = 'thunder_hail', [99] = 'thunder_hail'
}
local CITY_FILE, CITY_ALT
local function resolveCity()
    local base = tostring(SKIN and SKIN:GetVariable('CURRENTPATH') or '')
    local d = base .. '@Resources\\'
    CITY_FILE = d .. 'city.txt'
    CITY_ALT = d .. 'city_alt.txt'
end
pcall(resolveCity)
local savedText = nil
local savedIcon = nil
local lookupName, lookupRaw, lookupStage, rawBest, appliedName = nil, nil, nil, nil, nil

local function split(s)
    local t = {}
    for v in tostring(s or ''):gmatch('([^,]+)') do t[#t + 1] = tonumber(v) end
    return t
end

local function charLen(s)
    local i, n = 1, 0
    while i <= #s do
        local b = string.byte(s, i)
        if b and b >= 128 then i = i + 2 else i = i + 1 end
        n = n + 1
    end
    return n
end

local function cutChars(s, limit)
    local i, n = 1, 0
    while i <= #s do
        local b = string.byte(s, i)
        local step = (b and b >= 128) and 2 or 1
        n = n + 1
        if n >= limit then return s:sub(1, i + step - 1) end
        i = i + step
    end
    return s
end

local function weatherURL(lat, lon)
    return 'https://api.open-meteo.com/v1/forecast?latitude=' .. tostring(lat) ..
        '&longitude=' .. tostring(lon) ..
        '&current=temperature_2m,weather_code&daily=temperature_2m_max,temperature_2m_min,weather_code&forecast_days=7&timezone=Asia%2FShanghai'
end

local function setText(s)
    SKIN:Bang('!SetVariable', 'weatherText', s)
    SKIN:Bang('!SetVariable', 'weatherIcon', '')
    SKIN:Bang('!HideMeter', 'WeatherIcon')
    SKIN:Bang('!UpdateMeter', 'WeatherText')
    SKIN:Bang('!Redraw')
end

local function city() return SKIN:GetVariable('city') or '北京' end

local function readCity()
    pcall(resolveCity)
    local f = io.open(CITY_FILE, 'rb')
    if not f then f = io.open(CITY_ALT, 'rb') end
    if not f then return nil end
    local d = f:read('*a'); f:close()
    if not d then return nil end
    local n, la, lo = d:match('^([^|\r\n]+)|([%d%.%-]+)|([%d%.%-]+)')
    if not n or not tonumber(la) or not tonumber(lo) then return nil end
    return n, la, lo
end

local function saveCity(n, la, lo)
    pcall(resolveCity)
    local f = io.open(CITY_FILE, 'wb')
    if not f then f = io.open(CITY_ALT, 'wb') end
    if f then f:write(n .. '|' .. la .. '|' .. lo .. '\r\n'); f:close() end
end

local function trim(s) return (tostring(s or ''):gsub('^%s+', ''):gsub('%s+$', '')) end
local function validCoord(la, lo)
    la = tonumber(la); lo = tonumber(lo)
    if not la or not lo then return false end
    if la == 0 and lo == 0 then return false end
    return la >= -90 and la <= 90 and lo >= -180 and lo <= 180
end
local function notifySettings(ok)
    if (SKIN:GetVariable('cityFromSettings') or '') == '1' then
        SKIN:Bang('!SetVariable', 'cityFromSettings', '0')
        SKIN:Bang('!CommandMeasure', 'SettingsLua', 'cityResult(' .. (ok and 'true' or 'false') .. ')', 'FatFishNote\\settings')
    end
end

local function applyCity(n, la, lo, persist, doFetch)
    if not n or n == '' or not validCoord(la, lo) then return false end
    la = tonumber(la); lo = tonumber(lo)
    n = cutChars(n, 8)
    SKIN:Bang('!SetVariable', 'latitude', tostring(la))
    SKIN:Bang('!SetVariable', 'longitude', tostring(lo))
    SKIN:Bang('!SetVariable', 'city', n)
    SKIN:Bang('!SetVariable', 'queryCity', n)
    SKIN:Bang('!SetOption', 'MeasureWeather', 'URL', weatherURL(la, lo))
    if doFetch then
        SKIN:Bang('!EnableMeasure', 'MeasureWeather')
        SKIN:Bang('!CommandMeasure', 'MeasureWeather', 'Update')
    end
    setText(n .. ' --°')
    if persist then saveCity(n, la, lo) end
    return true
end

function Initialize()
    appliedName = nil
    local n, la, lo = readCity()
    local la0 = tonumber(SKIN:GetVariable('latitude') or '39.9042') or 39.9042
    local lo0 = tonumber(SKIN:GetVariable('longitude') or '116.4074') or 116.4074
    if n and validCoord(la, lo) then
        applyCity(n, tonumber(la), tonumber(lo), false, false)
        appliedName = n
    else
        -- missing / legacy 0,0 city files must never be fetched at (0,0)
        SKIN:Bang('!SetOption', 'MeasureWeather', 'URL', weatherURL(la0, lo0))
        SKIN:Bang('!EnableMeasure', 'MeasureWeather')
        SKIN:Bang('!CommandMeasure', 'MeasureWeather', 'Update')
        if n and n ~= '' then
            setText(n .. ' --°')
            lookup(n)
        else
            setText(city() .. ' --°')
        end
    end
end

-- Parse the count=20 result objects of the Open-Meteo geocoding response.
local function parseGeo(raw)
    local out = {}
    for obj in tostring(raw or ''):gmatch('{([^{}]*)}') do
        local name = obj:match('"name":"([^"]*)"')
        local la = tonumber(obj:match('"latitude":([%-%d%.]+)'))
        local lo = tonumber(obj:match('"longitude":([%-%d%.]+)'))
        if name and validCoord(la, lo) then
            out[#out + 1] = {
                name = name, la = la, lo = lo,
                pop = tonumber(obj:match('"population":([%d%.]+)')) or 0,
                admin1 = obj:match('"admin1":"([^"]*)"') or '',
                country = obj:match('"country":"([^"]*)"') or '',
            }
        end
    end
    return out
end

local function pickGeo(list)
    local best = nil
    for _, c in ipairs(list) do
        if not best or c.pop > best.pop then best = c end
    end
    return best
end

local function startGeo(q)
    SKIN:Bang('!SetVariable', 'queryCity', q)
    SKIN:Bang('!EnableMeasure', 'GeoQuery')
    SKIN:Bang('!CommandMeasure', 'GeoQuery', 'Update')
end

-- 城市查询：Open-Meteo 的中文裸名排序会先命中同名村镇（如“大同”先出黑龙江/贵州的村）。
-- 一次取 20 个候选，按 population 选主城；裸名候选都没有人口（大同）时再补“市”查一次。
function lookup(name)
    pcall(resolveCity)
    name = trim(name)
    if name == '' then return end
    savedText = SKIN:GetVariable('weatherText')
    savedIcon = SKIN:GetVariable('weatherIcon') or ''
    lookupName = name
    lookupRaw = name
    lookupStage = 'raw'
    rawBest = nil
    setText('查询中…')
    startGeo(name)
end

local function finishGeo(c)
    if not c then failCity(); return end
    local disp = (lookupName and lookupName ~= '') and lookupName or c.name
    if applyCity(disp, c.la, c.lo, true, true) then
        appliedName = disp
        SKIN:Bang('!Log', '切换城市：' .. disp .. '（' .. c.name .. (c.admin1 ~= '' and (' · ' .. c.admin1) or '') .. '） ' .. c.la .. ',' .. c.lo, 'Notice')
        notifySettings(true)
    else
        failCity()
    end
end

local function handleGeo(raw)
    local best = pickGeo(parseGeo(raw))
    if lookupStage == 'raw' then
        rawBest = best
        if best and best.pop > 0 then finishGeo(best); return end
        local suffix = lookupName .. '市'
        if lookupName:match('[市县区旗盟州]$') then finishGeo(best); return end
        lookupStage = 'suffix'
        setText('查询中…')
        startGeo(suffix)
        return
    end
    if best and best.pop > 0 then finishGeo(best); return end
    if rawBest then finishGeo(rawBest); return end
    if best then finishGeo(best); return end
    failCity()
end

-- Called by GeoQuery FinishAction (all capture data arrived atomically in GeoRaw).
function geoApply()
    pcall(resolveCity)
    local raw = SKIN:GetMeasure('GeoRaw'):GetStringValue() or ''
    handleGeo(raw)
end

function geoFail()
    handleGeo('')
end

function failCity()
    setText('未找到该城市')
    notifySettings(false)
    SKIN:Bang('!CommandMeasure', 'RestoreTimer', 'Execute 1')
end

function restoreCity()
    pcall(resolveCity)
    setText(savedText and savedText ~= '' and savedText or (city() .. ' --°'))
    if savedIcon and savedIcon ~= '' then
        SKIN:Bang('!SetVariable', 'weatherIcon', savedIcon)
        SKIN:Bang('!CommandMeasure', 'NoteLua', 'relayoutWeather()')
    end
end

-- 天气数据
function update()
    pcall(resolveCity)
    local t = SKIN:GetMeasure('MeasureTemp'):GetStringValue()
    local n = tonumber(t)
    if n then
        local c = tonumber(SKIN:GetMeasure('MeasureCode'):GetStringValue()) or -1
        local desc = ICONS[c] or '多云'
        SKIN:Bang('!SetVariable', 'weatherText', city() .. ' ' .. math.floor(n + 0.5) .. '° ' .. desc)
        SKIN:Bang('!SetVariable', 'weatherIcon', WICON[c] or 'mostly_cloudy')
        SKIN:Bang('!UpdateMeter', 'WeatherText')
    end
    local mx = split(SKIN:GetMeasure('MeasureMax'):GetStringValue())
    local mn = split(SKIN:GetMeasure('MeasureMin'):GetStringValue())
    local wc = split(SKIN:GetMeasure('MeasureWCode'):GetStringValue())
    for i = 0, 6 do
        if mx[i + 1] and mn[i + 1] and wc[i + 1] then
            local d = ICONS[wc[i + 1]] or '多云'
            SKIN:Bang('!SetVariable', 'wx' .. i, string.format('%s %d~%d°', d, math.floor(mn[i + 1] + 0.5), math.floor(mx[i + 1] + 0.5)))
        else
            SKIN:Bang('!SetVariable', 'wx' .. i, '—')
        end
    end
    SKIN:Bang('!SetVariable', 'retryCount', '0')
    SKIN:Bang('!CommandMeasure', 'RetryTimer', 'Stop 1')
    SKIN:Bang('!CommandMeasure', 'NoteLua', 'relayoutWeather()')
end

function fail()
    SKIN:Bang('!SetVariable', 'weatherText', city() .. ' --°')
    SKIN:Bang('!SetVariable', 'weatherIcon', '')
    for i = 0, 6 do SKIN:Bang('!SetVariable', 'wx' .. i, '--') end
    local r = tonumber(SKIN:GetVariable('retryCount')) or 0
    if r < 5 then
        SKIN:Bang('!SetVariable', 'retryCount', tostring(r + 1))
        SKIN:Bang('!CommandMeasure', 'RetryTimer', 'Execute 1')
    end
    SKIN:Bang('!CommandMeasure', 'NoteLua', 'relayoutWeather()')
end

function retry()
    local r = tonumber(SKIN:GetVariable('retryCount')) or 0
    if r <= 5 then
        SKIN:Bang('!CommandMeasure', 'MeasureWeather', 'Update')
    else
        SKIN:Bang('!CommandMeasure', 'RetryTimer', 'Stop 1')
    end
end