-- FatFishNote settings: 460x580, 3 tabs (weather / auto notes / skland)
local CITY, AUTO, SKLAND, SIGN
local function resolvePaths()
    local base = tostring(SKIN and SKIN:GetVariable('CURRENTPATH') or '')
    local d = base .. '..\\@Resources\\'
    CITY = d .. 'city.txt'
    AUTO = d .. 'autonote.txt'
    SKLAND = d .. 'skland.local.txt'
    SIGN = d .. 'skland_sign.txt'
    HINTS = d .. 'hints.txt'
    TABFLAG = d .. 'settings_tab.txt'
end
pcall(resolvePaths)

local PAL = { text='235,238,245', textDim='220,215,240', accent='176,158,255', accentBlue='120,220,255', buttonBg='72,87,150', white='255,255,255', boardBorder='255,255,255,36', boardHighlight='255,255,255,31', themes={} }
local THEME_VARS = {
    weather = { bg='Card3Bg', stroke='Card3Stroke', accent='Card3Accent', head='Card3Head' },
    auto = { bg='Card1Bg', stroke='Card1Stroke', accent='Card1Accent', head='Card1Head' },
    skland = { bg='Card2Bg', stroke='Card2Stroke', accent='Card2Accent', head='Card2Head' },
    help = { bg='Card4Bg', stroke='Card4Stroke', accent='Card4Accent', head='Card4Head' }
}
local THEME_FALLBACK = {
    weather = { bg='30,50,84,215', stroke='116,166,248,90', accent='116,166,248', head='230,238,251,245' },
    auto = { bg='24,58,54,215', stroke='94,196,168,85', accent='94,196,168', head='229,243,239,245' },
    skland = { bg='54,42,82,215', stroke='179,150,245,85', accent='179,150,245', head='239,235,249,245' },
    help = { bg='90,68,46,215', stroke='242,185,110,90', accent='242,185,110', head='247,239,228,245' },
}
local function loadPal()
    PAL.text = SKIN:GetVariable('TextMain') or PAL.text
    PAL.textDim = SKIN:GetVariable('TextDim') or PAL.textDim
    PAL.accent = SKIN:GetVariable('Accent') or PAL.accent
    PAL.accentBlue = SKIN:GetVariable('AccentBlue') or PAL.accentBlue
    PAL.buttonBg = SKIN:GetVariable('ButtonBg') or PAL.buttonBg
    PAL.white = SKIN:GetVariable('LineWhite') or PAL.white
    PAL.boardBorder = SKIN:GetVariable('BoardBorder') or PAL.boardBorder
    PAL.boardHighlight = SKIN:GetVariable('BoardHighlight') or PAL.boardHighlight
    for key, v in pairs(THEME_VARS) do
        local fb = THEME_FALLBACK[key]
        PAL.themes[key] = {
            bg = SKIN:GetVariable(v.bg) or fb.bg,
            stroke = SKIN:GetVariable(v.stroke) or fb.stroke,
            accent = SKIN:GetVariable(v.accent) or fb.accent,
            head = SKIN:GetVariable(v.head) or fb.head,
        }
    end
end
local function themeOf(key) return PAL.themes[key] or THEME_FALLBACK[key] end

local PRESETS = { { '北京', 39.9042, 116.4074 }, { '杭州', 30.2741, 120.1551 }, { '太原', 37.8706, 112.5489 }, { '上海', 31.2304, 121.4737 }, { '广州', 23.1291, 113.2644 }, { '成都', 30.5728, 104.0668 } }
local MODE_KEYS = { 'cycle', 'interval', 'date', 'monthly' }
local mode = 'cycle'
local modeOn = { cycle = true, interval = false, date = false, monthly = false }
local panelMode = 'cycle'
local currentTab = 'weather'
local skConfigured = false
local skOn = false
local skBusy = false
local hintOn = false

local function rd(p)
    if not p then pcall(resolvePaths); p = CITY end
    if not p then return nil end
    local f = io.open(p, 'rb')
    if not f then return nil end
    local d = f:read('*a'); f:close(); return d
end
local function wr(p, data)
    if not p then pcall(resolvePaths) end
    if not p then return end
    local f = io.open(p, 'wb')
    if f then f:write(data); f:close() end
end
local function lines(s) local t = {}; for v in tostring(s or ''):gmatch('[^\r\n]+') do t[#t + 1] = v end; return t end
local function setOpt(n, k, v) SKIN:Bang('!SetOption', n, k, tostring(v)) end
local function vis(n, on) setOpt(n, 'Hidden', on and '0' or '1') end
local function status(s, err)
    setOpt('Status', 'FontColor', err and '255,120,120,255' or '200,200,220,200')
    setOpt('Status', 'Text', s)
    SKIN:Bang('!UpdateMeter', 'Status'); SKIN:Bang('!Redraw')
end
local function setText(n, v)
    SKIN:Bang('!TextEdit:SetText', n, tostring(v))
    SKIN:Bang('!UpdateMeter', n); SKIN:Bang('!Redraw')
end
local function setVar(k, v) SKIN:Bang('!SetVariable', k, tostring(v)) end
local function showList(list, on) for _, n in ipairs(list) do vis(n, on) end end

local WEATHER = { 'WeatherHint', 'CityBg', 'CityInput', 'SaveCityBg', 'SaveCity',
    'P1Bg', 'P1', 'P2Bg', 'P2', 'P3Bg', 'P3', 'P4Bg', 'P4', 'P5Bg', 'P5', 'P6Bg', 'P6',
    'WeatherInfoBg', 'WeatherInfoGlowMask', 'WeatherInfoGlow', 'WeatherInfoBarClip', 'WeatherInfoBar', 'WeatherInfoHead', 'WeatherInfo' }

local AUTO_M = { 'ModeHint', 'ModeEditHint',
    'ModeCycleBg', 'ModeCycle', 'ModeIntervalBg', 'ModeInterval', 'ModeDateBg', 'ModeDate', 'ModeMonthBg', 'ModeMonth',
    'BaseLabel', 'BaseBg', 'BaseInput', 'BaseHint', 'BaseFixed',
    'CycleLabel', 'CycleBg', 'CycleInput', 'Cycle3Bg', 'Cycle3', 'Cycle5Bg', 'Cycle5', 'Cycle7Bg', 'Cycle7',
    'IntervalLabel', 'IntervalBg', 'IntervalInput', 'DDayLabel', 'DDayBg', 'DDayInput',
    'HeadDay', 'HeadName', 'HeadText',
    'TNameLabel', 'TNameBg', 'TNameInput', 'TTextLabel', 'TTextBg', 'TTextInput', 'ModeClearBg', 'ModeClear',
    'SaveAllBg', 'SaveAll', 'SaveHint' }
for i = 1, 7 do
    for _, pre in ipairs({ 'DayLabel', 'NBg', 'NBox', 'TBg', 'TBox' }) do AUTO_M[#AUTO_M + 1] = pre .. i end
end

local SKLAND_M = { 'SkTitle', 'SkStateText', 'SkSwitch', 'SkInfoBg', 'SkInfoGlowMask', 'SkInfoGlow', 'SkInfoBarClip', 'SkInfoBar',
    'SkConfigured', 'SkToday', 'SkInfo', 'SkRunBg', 'SkRun', 'SkRunHint', 'SkNotesBg', 'SkNotes' }

local HELP_SCROLL_M = {
    { 'HelpSecMouse', 8 }, { 'HelpRow1', 22 }, { 'HelpKey1', 40 }, { 'HelpDesc1', 40 },
    { 'HelpRow2', 62 }, { 'HelpKey2', 80 }, { 'HelpDesc2', 80 }, { 'HelpRow3', 102 },
    { 'HelpKey3', 120 }, { 'HelpDesc3', 120 }, { 'HelpRow4', 142 }, { 'HelpKey4', 160 },
    { 'HelpDesc4', 160 }, { 'HelpRow5', 182 }, { 'HelpKey5', 200 }, { 'HelpDesc5', 200 },
    { 'HelpRow6', 222 }, { 'HelpKey6', 240 }, { 'HelpDesc6', 240 }, { 'HelpSecKeys', 276 },
    { 'HelpHotRow1', 292 }, { 'HelpHotKey1', 310 }, { 'HelpHotDesc1', 310 }, { 'HelpHotRow2', 332 },
    { 'HelpHotKey2', 350 }, { 'HelpHotDesc2', 350 }, { 'HelpHotHint', 386 }, { 'HelpSecData', 416 },
    { 'HelpData1', 434 }, { 'HelpData2', 454 }, { 'HelpData3', 474 }, { 'HelpSecUpdates', 504 },
    { 'HelpUpd14', 524 }, { 'HelpUpd14a', 524 }, { 'HelpUpd14b', 542 },
    { 'HelpUpd13', 568 }, { 'HelpUpd13a', 568 }, { 'HelpUpd13b', 586 },
    { 'HelpUpd12', 612 }, { 'HelpUpd12a', 612 }, { 'HelpUpd12b', 630 }, { 'HelpUpd11', 656 },
    { 'HelpUpd11a', 656 }, { 'HelpUpd11b', 674 }, { 'HelpUpd10', 700 }, { 'HelpUpd10a', 700 },
    { 'HelpUpd9', 726 }, { 'HelpUpd9a', 726 }, { 'HelpUpdNote', 748 },
}
local HELP_FIXED_M = { 'HelpTitle', 'HelpVersion', 'HelpSub', 'HelpClip', 'HelpWheel', 'HelpTrack', 'HelpThumb', 'HelpBarHit',
    'HelpTipLabel', 'HelpTipState', 'HelpSwitch', 'HelpTipHint' }
local HELP_FIXED_Y = { HelpTitle = 112, HelpVersion = 112, HelpSub = 134, HelpClip = 152, HelpWheel = 152, HelpTrack = 152, HelpThumb = 152, HelpBarHit = 152,
    HelpTipLabel = 512, HelpTipState = 512, HelpSwitch = 498, HelpTipHint = 538 }
local HELP_M = {}
for _, n in ipairs(HELP_FIXED_M) do HELP_M[#HELP_M + 1] = n end
for _, it in ipairs(HELP_SCROLL_M) do HELP_M[#HELP_M + 1] = it[1] end

-- Help page is a fixed-height viewport; wheel / draggable progress thumb scroll it.
local HELP_VIEW_Y, HELP_VIEW_H, HELP_CONTENT_H, HELP_THUMB_MIN = 152, 330, 764, 24
local helpScroll, helpDragging, helpThumbH = 0, false, 180
local function helpMaxScroll() return math.max(0, HELP_CONTENT_H - HELP_VIEW_H) end

local function modeLabel(m)
    return ({ cycle = '周期循环', interval = '间隔单发', ['date'] = '日期单发', monthly = '月内循环' })[m] or m
end

-- ---------- skland local state (stored in git-ignored skland.local.txt) ----------
local function readSkland()
    pcall(resolvePaths)
    local d = rd(SKLAND)
    skConfigured = false
    skOn = false
    if not d then return end
    local py = d:match('PYW%s*=%s*([^\r\n]+)')
    local sc = d:match('SCRIPT%s*=%s*([^\r\n]+)')
    if not (py and py:match('%S') and sc and sc:match('%S')) then return end
    skConfigured = true
    local en = d:match('ENABLED%s*=%s*([01])')
    -- Missing ENABLED keeps the previous behaviour (on) for existing local setups.
    skOn = (en ~= '0')
end

local function writeSklandOn(on)
    pcall(resolvePaths)
    local d = rd(SKLAND)
    if not d then return false end
    local v = on and '1' or '0'
    if d:match('ENABLED%s*=%s*[01]') then
        d = d:gsub('ENABLED%s*=%s*[01]', 'ENABLED=' .. v, 1)
    else
        if d ~= '' and not d:match('[\r\n]$') then d = d .. '\r\n' end
        d = d .. 'ENABLED=' .. v .. '\r\n'
    end
    wr(SKLAND, d)
    return true
end

local function skPaint()
    local sk = themeOf('skland')
    local configured = skConfigured
    local todayDone = false
    local d = configured and rd(SIGN) or nil
    if d and d:find(os.date('%Y-%m-%d'), 1, true) then todayDone = true end
    setOpt('SkStateText', 'Text', configured and (skOn and '已开启' or '已关闭') or '未配置')
    setOpt('SkStateText', 'FontColor', configured and (skOn and (sk.accent .. ',255') or (PAL.textDim .. ',200')) or '255,140,140,230')
    setOpt('SkConfigured', 'Text', configured and '本机脚本：已配置（Python + 签到脚本）' or '本机脚本：未配置')
    if not configured then
        setOpt('SkToday', 'Text', '今日状态：未配置本地签到脚本')
    elseif todayDone then
        setOpt('SkToday', 'Text', '今日状态：已签到（签到结果会写入当天便签）')
    else
        setOpt('SkToday', 'Text', '今日状态：尚未签到')
    end
    local sh
    if configured and skOn then
        sh = 'Rectangle 0,0,54,28,14 | Fill Color ' .. sk.accent .. ',255 | StrokeWidth 1 | Stroke Color ' .. sk.accent .. ',255'
        setOpt('SkSwitch', 'Shape', sh)
        setOpt('SkSwitch', 'Shape2', 'Ellipse 41,14,9 | Fill Color 22,24,38,255')
    else
        sh = 'Rectangle 0,0,54,28,14 | Fill Color 44,62,96,225 | StrokeWidth 1 | Stroke Color ' .. sk.accent .. ',80'
        setOpt('SkSwitch', 'Shape', sh)
        setOpt('SkSwitch', 'Shape2', 'Ellipse 13,14,9 | Fill Color 236,238,246,220')
    end
    SKIN:Bang('!UpdateMeter', 'SkSwitch'); SKIN:Bang('!UpdateMeter', 'SkStateText')
    SKIN:Bang('!UpdateMeter', 'SkConfigured'); SKIN:Bang('!UpdateMeter', 'SkToday')
end

-- ---------- operation hints: stored in @Resources/hints.txt ----------
local function readHints()
    pcall(resolvePaths)
    local d = tostring(rd(HINTS) or '')
    hintOn = (d:sub(1, 1) == '1')
end

local function applyHelpScroll()
    local maxS = helpMaxScroll()
    if helpScroll < 0 then helpScroll = 0 elseif helpScroll > maxS then helpScroll = maxS end
    for _, it in ipairs(HELP_SCROLL_M) do setOpt(it[1], 'Y', it[2] - helpScroll) end
    local th = math.max(HELP_THUMB_MIN, math.floor(HELP_VIEW_H * HELP_VIEW_H / HELP_CONTENT_H + 0.5))
    if th > HELP_VIEW_H then th = HELP_VIEW_H end
    helpThumbH = th
    local travel = HELP_VIEW_H - th
    local ty = HELP_VIEW_Y + ((maxS > 0) and (helpScroll / maxS) * travel or 0)
    local accent = PAL.accent or '245,201,123'
    setOpt('HelpThumb', 'Y', math.floor(ty + 0.5))
    setOpt('HelpThumb', 'Shape', 'Rectangle 0,0,4,' .. th .. ',2 | Fill Color ' .. accent .. ',195 | StrokeWidth 0')
    for _, it in ipairs(HELP_SCROLL_M) do SKIN:Bang('!UpdateMeter', it[1]) end
    SKIN:Bang('!UpdateMeter', 'HelpThumb')
    SKIN:Bang('!Redraw')
end

function helpWheel(dir)
    helpScroll = (helpScroll or 0) + (tonumber(dir) or 0) * 44
    applyHelpScroll()
end

local function helpFromBar(y)
    local maxS = helpMaxScroll()
    if maxS <= 0 then helpScroll = 0; applyHelpScroll(); return end
    local th = helpThumbH or 180
    local travel = HELP_VIEW_H - th
    if travel < 1 then travel = 1 end
    local ratio = ((tonumber(y) or 0) - HELP_VIEW_Y - th / 2) / travel
    if ratio < 0 then ratio = 0 elseif ratio > 1 then ratio = 1 end
    helpScroll = ratio * maxS
    applyHelpScroll()
end

function helpBarDown(y)
    if currentTab ~= 'help' then return end
    helpDragging = true
    helpFromBar(y)
end

function helpBarDrag(y)
    if not helpDragging then return end
    helpFromBar(y)
end

function helpBarUp()
    helpDragging = false
    SKIN:Bang('!CommandMeasure', 'SettingsMouse', 'Stop')
end

local function paintHelp()
    local on = hintOn
    local accent = PAL.accent or '245,201,123'
    if on then
        setOpt('HelpSwitch', 'Shape', 'Rectangle 0,0,54,28,14 | Fill Color ' .. accent .. ',255 | StrokeWidth 1 | Stroke Color ' .. accent .. ',255')
        setOpt('HelpSwitch', 'Shape2', 'Ellipse 41,14,9 | Fill Color 22,24,38,255')
        setOpt('HelpTipState', 'Text', '已开启')
        setOpt('HelpTipState', 'FontColor', accent .. ',255')
    else
        setOpt('HelpSwitch', 'Shape', 'Rectangle 0,0,54,28,14 | Fill Color 44,62,96,235 | StrokeWidth 1 | Stroke Color 255,255,255,42')
        setOpt('HelpSwitch', 'Shape2', 'Ellipse 13,14,9 | Fill Color 190,198,220,150')
        setOpt('HelpTipState', 'Text', '已关闭')
        setOpt('HelpTipState', 'FontColor', (PAL.textDim or '184,196,220') .. ',210')
    end
    for _, n in ipairs({ 'HelpSwitch', 'HelpTipState' }) do SKIN:Bang('!UpdateMeter', n) end
    applyHelpScroll()
    SKIN:Bang('!Redraw')
end
function toggleHints()
    readHints()
    hintOn = not hintOn
    pcall(resolvePaths)
    wr(HINTS, hintOn and '1\r\n' or '0\r\n')
    paintHelp()
    SKIN:Bang('!CommandMeasure', 'NoteLua', 'reloadHints()', 'FatFishNote')
    if hintOn then
        status('界面悬停提示：已开启（只恢复图标按钮的 5 条提示）')
    else
        status('界面悬停提示：已关闭（操作说明仍在「帮助」页）')
    end
end

-- ---------- tabs ----------
local function paintTabs()
    if currentTab == 'skland' and not skConfigured then currentTab = 'weather' end
    local tabs = { { bg = 'TabWeatherBg', txt = 'TabWeather', key = 'weather', theme = 'weather', w = 80 }, { bg = 'TabAutoBg', txt = 'TabAuto', key = 'auto', theme = 'auto', w = 124 }, { bg = 'TabSklandBg', txt = 'TabSkland', key = 'skland', theme = 'skland', w = 112 }, { bg = 'TabHelpBg', txt = 'TabHelp', key = 'help', theme = 'help', w = 72 } }
    for _, t in ipairs(tabs) do
        local hide = (t.key == 'skland' and not skConfigured)
        vis(t.bg, not hide); vis(t.txt, not hide)
        local on = (currentTab == t.key)
        local th = themeOf(t.theme)
        if on then
            setOpt(t.bg, 'Shape', 'Rectangle 0,0,' .. t.w .. ',30,10 | Fill Color ' .. th.accent .. ',48 | StrokeWidth 1.3 | Stroke Color ' .. th.accent .. ',190')
            setOpt(t.txt, 'FontColor', th.head)
        else
            setOpt(t.bg, 'Shape', 'Rectangle 0,0,' .. t.w .. ',30,10 | Fill Color 44,62,96,178 | StrokeWidth 1 | Stroke Color 255,255,255,26')
            setOpt(t.txt, 'FontColor', '220,226,242,222')
        end
    end
end

-- ---------- rounded focus ring (replaces TextEdit's square native focus border) ----------
local function inputFocusSpec(name)
    if name == 'CityInput' then return 'weather', 24, 132, 304, 34, 9 end
    if name == 'BaseInput' then return 'auto', 104, 164, 200, 34, 9 end
    if name == 'CycleInput' then return 'auto', 104, 204, 64, 34, 9 end
    if name == 'IntervalInput' then return 'auto', 104, 204, 90, 34, 9 end
    if name == 'DDayInput' then return 'auto', 104, 164, 90, 34, 9 end
    if name == 'TNameInput' then
        return 'auto', 104, (panelMode == 'interval' and 244 or 204), 220, 34, 9
    end
    if name == 'TTextInput' then
        -- outline the visible 332px field container (the text node itself is 312px)
        return 'auto', 104, (panelMode == 'interval' and 284 or 244), 332, 56, 9
    end
    local i = name:match('^NBox(%d)$')
    if i then return 'auto', 52, 264 + (tonumber(i) - 1) * 28, 116, 26, 8 end
    local j = name:match('^TBox(%d)$')
    if j then return 'auto', 178, 264 + (tonumber(j) - 1) * 28, 258, 26, 8 end
    return nil
end

function focusRing(name)
    local thk, x, y, w, h, r = inputFocusSpec(name)
    if not thk then return end
    local th = themeOf(thk)
    setOpt('EditFocusRing', 'X', x); setOpt('EditFocusRing', 'Y', y)
    setOpt('EditFocusRing', 'Shape', 'Rectangle 0,0,' .. w .. ',' .. h .. ',' .. r .. ' | Fill Color 0,0,0,0 | StrokeWidth 1.8 | Stroke Color ' .. th.accent .. ',240')
    vis('EditFocusRing', true)
    SKIN:Bang('!UpdateMeter', 'EditFocusRing'); SKIN:Bang('!Redraw')
end

function unfocusRing()
    vis('EditFocusRing', false)
    SKIN:Bang('!UpdateMeter', 'EditFocusRing'); SKIN:Bang('!Redraw')
end

-- Auto height: panel/footer follow the lowest visible content. The full 580px is
-- used only when the rule table shows 7 rows; other tabs/modes shrink to fit.
local function applyHeight()
    local cb
    if currentTab == 'weather' then
        cb = 336
    elseif currentTab == 'skland' then
        cb = 399
    elseif currentTab == 'help' then
        cb = 542
    else
        local isTable = (panelMode == 'cycle' or panelMode == 'monthly')
        if isTable then
            local n = tonumber(SKIN:GetVariable('cycleInput')) or 2
            n = math.max(1, math.min(7, n))
            local rowBottom = 264 + (n - 1) * 28 + 26
            local saveY = rowBottom + 10
            cb = saveY + 34
        elseif panelMode == 'interval' then
            cb = 394
        else
            cb = 354
        end
    end
    local fy = cb + 18
    -- Footer: buttons moved 10px lower (bg fy+11..fy+45, CenterCenter text at
    -- fy+28); the panel default height grows 10px so the 14px bottom margin stays.
    -- Status is a 216x32 two-line block (ClipString=2), centred at fy+28.
    local h = fy + 59
    setOpt('PanelBg', 'H', h)
    local rect = 'Rectangle 0,0,460,' .. h .. ',16'
    setOpt('PanelMask', 'Shape', rect .. ' | Fill Color 255,255,255,255 | StrokeWidth 0')
    setOpt('PanelFill', 'Shape', rect .. ' | Fill LinearGradient FBase | StrokeWidth 0')
    setOpt('PanelBorder', 'Shape', rect .. ' | Fill Color 0,0,0,0 | StrokeWidth 1 | Stroke Color ' .. PAL.boardBorder)
    setOpt('PanelBorder', 'Shape2', 'Rectangle 2,1,456,1,0 | Fill Color ' .. PAL.boardHighlight .. ' | StrokeWidth 0')
    setOpt('FootLine', 'Y', fy)
    setOpt('Status', 'Y', fy + 28)
    setOpt('OpenNoteBg', 'Y', fy + 11)
    setOpt('CloseBg', 'Y', fy + 11)
    setOpt('OpenNote', 'Y', fy + 28)
    setOpt('Close', 'Y', fy + 28)
end

local ROW_PRE = { 'DayLabel', 'NBg', 'NBox', 'TBg', 'TBox' }
local function parkRows()
    for i = 1, 7 do
        for _, pre in ipairs(ROW_PRE) do
            local n = pre .. i
            setOpt(n, 'Y', -600); vis(n, false)
        end
    end
end

local function paintPresets()
    local th = themeOf('weather')
    local cur = tostring(SKIN:GetVariable('cityInput') or ''):gsub('^%s+', ''):gsub('%s+$', '')
    for i, p in ipairs(PRESETS) do
        if p[1] == cur then
            setOpt('P' .. i .. 'Bg', 'Shape', 'Rectangle 0,0,62,30,9 | Fill Color ' .. th.accent .. ',52 | StrokeWidth 1.2 | Stroke Color ' .. th.accent .. ',195')
            setOpt('P' .. i, 'FontColor', th.head)
        else
            setOpt('P' .. i .. 'Bg', 'Shape', 'Rectangle 0,0,62,30,9 | Fill Color 44,62,96,178 | StrokeWidth 1 | Stroke Color 255,255,255,26')
            setOpt('P' .. i, 'FontColor', '220,226,242,232')
        end
    end
end

local function paintFooter()
    -- Footer actions follow the active tab theme, like SkRun / ModeClear.
    local th = themeOf(currentTab)
    setOpt('OpenNoteBg', 'Shape', 'Rectangle 0,0,116,34,9 | Fill Color 44,62,96,225 | StrokeWidth 1 | Stroke Color ' .. th.accent .. ',120')
    setOpt('CloseBg', 'Shape', 'Rectangle 0,0,60,34,9 | Fill Color 44,62,96,225 | StrokeWidth 1 | Stroke Color ' .. th.accent .. ',120')
    setOpt('OpenNote', 'FontColor', th.head)
    setOpt('Close', 'FontColor', th.head)
    for _, n in ipairs({ 'OpenNoteBg', 'CloseBg', 'OpenNote', 'Close' }) do SKIN:Bang('!UpdateMeter', n) end
end

local function applyTab()
    if currentTab == 'skland' and not skConfigured then currentTab = 'weather' end
    paintFooter()
    local isW = currentTab == 'weather'
    local isA = currentTab == 'auto'
    local isK = currentTab == 'skland' and skConfigured
    local isH = currentTab == 'help'
    showList(WEATHER, isW)
    if isW then paintPresets() end
    showList(AUTO_M, false)
    parkRows()
    -- SaveAll/ModeClear move with the table; when leaving the auto tab their
    -- hidden positions must not stay at y=464 (that imposed a 464px floor).
    for _, n in ipairs({ 'SaveAllBg', 'SaveAll', 'SaveHint', 'ModeClearBg', 'ModeClear' }) do
        setOpt(n, 'Y', -600); vis(n, false)
    end
    showList(SKLAND_M, isK)
    showList(HELP_M, isH)
    -- Hidden help meters at their real Y still made DynamicWindowSize keep a
    -- transparent strip on weather/auto (help page is taller). Park them offscreen
    -- when leaving Help and restore their base Y before painting Help again.
    for n, y in pairs(HELP_FIXED_Y) do setOpt(n, 'Y', isH and y or -600) end
    vis('EditFocusRing', false)
    if isA then
        showList(AUTO_M, true)
        applyPanel(true)
    elseif isK then
        skPaint()
    elseif isH then
        paintHelp()
    end
    applyHeight()
    SKIN:Bang('!UpdateMeter', '*'); SKIN:Bang('!Redraw')
end

function tab(name)
    if name == 'skland' and not skConfigured then status('本机未配置森空岛签到'); return end
    if name ~= 'weather' and name ~= 'auto' and name ~= 'skland' and name ~= 'help' then return end
    currentTab = name
    pcall(resolvePaths)
    -- consume a pending openHelp flag even when the settings window was already
    -- open (the cross-config tab('help') call lands here, not in boot).
    wr(TABFLAG, '')
    if name == 'skland' then readSkland() end
    paintTabs(); applyTab()
end

-- ---------- auto-note rule UI ----------
function showRows(n)
    n = tonumber(n) or 2
    if n < 1 then n = 1 end
    if n > 7 then n = 7 end
    local isTable = (panelMode == 'cycle' or panelMode == 'monthly')
    for i = 1, 7 do
        local v = (i <= n) and (currentTab == 'auto') and isTable
        local rowY = 264 + (i - 1) * 28
        for _, pre in ipairs(ROW_PRE) do
            local nm = pre .. i
            if v then
                -- DayLabel is a LeftCenter string: Y is its centre, not its top.
                setOpt(nm, 'Y', pre == 'DayLabel' and (rowY + 14) or rowY)
            else
                setOpt(nm, 'Y', -600)
            end
            vis(nm, v)
        end
    end
    SKIN:Bang('!UpdateMeter', '*'); SKIN:Bang('!Redraw')
end

local function paintButtons()
    local th = themeOf('auto')
    local btns = { { 'ModeCycle', 'cycle' }, { 'ModeInterval', 'interval' }, { 'ModeDate', 'date' }, { 'ModeMonth', 'monthly' } }
    for _, k in ipairs(btns) do
        local m = k[2]
        local on = modeOn[m]
        local editing = (panelMode == m)
        local fill, stroke, sw, fc
        if on then
            fill = th.accent .. ',52'
            stroke = editing and '255,255,255,235' or (th.accent .. ',195')
            sw = editing and 2 or 1.2
            fc = th.head
        else
            fill = editing and '44,62,96,210' or '44,62,96,178'
            stroke = editing and '255,255,255,235' or '255,255,255,26'
            sw = editing and 2 or 1
            fc = editing and (th.accent .. ',255') or '222,228,242,232'
        end
        setOpt(k[1] .. 'Bg', 'Shape', 'Rectangle 0,0,96,30,9 | Fill Color ' .. fill .. ' | StrokeWidth ' .. sw .. ' | Stroke Color ' .. stroke)
        setOpt(k[1], 'FontColor', fc)
    end
end

-- Build all positions/visibility for the auto-notes page. If `force` is false the
-- page is not active and everything stays hidden (prevents leaks onto other tabs).
applyPanel = function(force)
    local th = themeOf('auto')
    local isTable = (panelMode == 'cycle' or panelMode == 'monthly')
    local baseOn = (panelMode == 'cycle' or panelMode == 'interval')
    local onText = not isTable
    local show = (currentTab == 'auto' or force == true) and currentTab == 'auto'
    local function av(n, on) vis(n, on and show) end

    vis('ModeHint', show); vis('ModeEditHint', show)
    for _, n in ipairs({ 'ModeCycleBg', 'ModeCycle', 'ModeIntervalBg', 'ModeInterval', 'ModeDateBg', 'ModeDate', 'ModeMonthBg', 'ModeMonth' }) do vis(n, show) end

    av('BaseLabel', baseOn); av('BaseBg', baseOn); av('BaseInput', baseOn); av('BaseHint', panelMode == 'cycle')
    av('BaseFixed', panelMode == 'monthly')
    if panelMode == 'monthly' then
        local mm = tonumber(os.date('%m')) or 1
        setOpt('BaseFixed', 'Text', '起始日期固定为 ' .. mm .. ' 月 1 日')
    end
    av('IntervalLabel', panelMode == 'interval'); av('IntervalBg', panelMode == 'interval'); av('IntervalInput', panelMode == 'interval')
    av('DDayLabel', panelMode == 'date'); av('DDayBg', panelMode == 'date'); av('DDayInput', panelMode == 'date')
    for _, n in ipairs({ 'CycleLabel', 'CycleBg', 'CycleInput', 'Cycle3Bg', 'Cycle3', 'Cycle5Bg', 'Cycle5', 'Cycle7Bg', 'Cycle7' }) do av(n, isTable) end
    for _, n in ipairs({ 'HeadDay', 'HeadName', 'HeadText' }) do av(n, isTable) end

    for _, n in ipairs({ 'TNameLabel', 'TNameBg', 'TNameInput', 'TTextLabel', 'TTextBg', 'TTextInput' }) do av(n, onText) end
    av('ModeClearBg', true); av('ModeClear', true)
    av('SaveAllBg', true); av('SaveAll', true); av('SaveHint', true)

    local saveY
    if not isTable then parkRows() end
    if isTable then
        local n = tonumber(SKIN:GetVariable('cycleInput')) or 2
        n = math.max(1, math.min(7, n))
        local rowBottom = 264 + (n - 1) * 28 + 26
        saveY = rowBottom + 10
        showRows(n)
        setOpt('ModeClearBg', 'Shape', 'Rectangle 0,0,64,34,9 | Fill Color 44,62,96,225 | StrokeWidth 1 | Stroke Color ' .. th.accent .. ',120')
        setOpt('ModeClearBg', 'X', 172); setOpt('ModeClearBg', 'Y', saveY)
        setOpt('ModeClear', 'X', 204); setOpt('ModeClear', 'Y', saveY + 17); setOpt('ModeClear', 'W', 64); setOpt('ModeClear', 'H', 34)
        setOpt('ModeClear', 'FontSize', 10); setOpt('ModeClear', 'FontColor', th.head)
        setOpt('SaveHint', 'X', 250); setOpt('SaveHint', 'W', 186)
    else
        local tnY, ttY
        if panelMode == 'interval' then tnY, ttY, saveY = 244, 284, 360 else tnY, ttY, saveY = 204, 244, 320 end
        setOpt('TNameLabel', 'Y', tnY + 17); setOpt('TNameBg', 'Y', tnY); setOpt('TNameInput', 'Y', tnY)
        setOpt('TTextLabel', 'Y', ttY + 16); setOpt('TTextBg', 'Y', ttY); setOpt('TTextInput', 'Y', ttY)
        setOpt('ModeClearBg', 'Shape', 'Rectangle 0,0,64,34,9 | Fill Color 44,62,96,225 | StrokeWidth 1 | Stroke Color ' .. th.accent .. ',120')
        setOpt('ModeClearBg', 'X', 334); setOpt('ModeClearBg', 'Y', tnY)
        setOpt('ModeClear', 'X', 366); setOpt('ModeClear', 'Y', tnY + 17); setOpt('ModeClear', 'W', 64); setOpt('ModeClear', 'H', 34)
        setOpt('ModeClear', 'FontSize', 10); setOpt('ModeClear', 'FontColor', th.head)
        setOpt('SaveHint', 'X', 174); setOpt('SaveHint', 'W', 262)
    end
    setOpt('SaveAllBg', 'Y', saveY); setOpt('SaveAll', 'Y', saveY + 17); setOpt('SaveHint', 'Y', saveY + 17)
    setOpt('ModeEditHint', 'Text', '当前编辑：' .. modeLabel(panelMode) .. ' · 左键选中 · 右键开关')
    paintButtons()
    applyHeight()
    SKIN:Bang('!UpdateMeter', '*'); SKIN:Bang('!Redraw')
end

-- Backwards-compatible helper used by boot/refill only; layout is now fixed.
function layoutBottom(rowBottom) end
function setHeight(n, intervalMode) end

local function enabledList()
    local out = {}
    for _, k in ipairs(MODE_KEYS) do if modeOn[k] then out[#out + 1] = k end end
    return out
end

function toggleMode(m)
    modeOn[m] = not modeOn[m]
    panelMode = m
    applyPanel()
    if modeOn[m] then
        status('已开启：' .. modeLabel(m))
    else
        status('已关闭：' .. modeLabel(m))
    end
end

function openMode(m)
    panelMode = m
    applyPanel()
    status('已选中：' .. modeLabel(m) .. '#CRLF#（右键可开启 / 关闭）')
end

function setMode(m)
    if m == 'cycle' or m == 'interval' or m == 'date' or m == 'monthly' then openMode(m) end
end

function setCycle(n)
    n = tonumber(n) or 2
    n = math.max(1, math.min(7, n))
    setVar('cycleInput', tostring(n)); setText('CycleInput', tostring(n))
    showRows(n)
    if currentTab == 'auto' then applyPanel() else applyHeight() end
    status('循环天数：' .. tostring(n))
end

function clearMode(m)
    m = m or panelMode
    if m == 'cycle' or m == 'monthly' then
        for i = 1, 7 do setVar('n' .. i, ''); setVar('t' .. i, ''); setText('NBox' .. i, ''); setText('TBox' .. i, '') end
        setVar('cycleInput', '2'); setText('CycleInput', '2')
        showRows(2)
    elseif m == 'interval' then
        setVar('intervalInput', '7'); setText('IntervalInput', '7')
        setVar('tnameInput', ''); setText('TNameInput', '')
        setVar('ttextInput', ''); setText('TTextInput', '')
    else
        setVar('ddayInput', '1'); setText('DDayInput', '1')
        setVar('tnameInput', ''); setText('TNameInput', '')
        setVar('ttextInput', ''); setText('TTextInput', '')
    end
    if currentTab == 'auto' then applyPanel() else applyHeight() end
    status('已清空「' .. modeLabel(m) .. '」的配置（保存后生效）')
    SKIN:Bang('!UpdateMeter', '*'); SKIN:Bang('!Redraw')
end

function saveAll()
    pcall(resolvePaths)
    local base = tostring(SKIN:GetVariable('baseInput') or '')
    base = base:gsub('%s+', '')
    local needBase = modeOn.cycle or modeOn.interval or modeOn.date
    if needBase then
        local y, m, d = base:match('^(%d%d%d%d)%-(%d%d)%-(%d%d)$')
        local ok = false
        if y and m and d then
            local mm, dd = tonumber(m), tonumber(d)
            ok = (mm >= 1 and mm <= 12 and dd >= 1 and dd <= 31)
        end
        if not ok then status('起始日期格式应为 YYYY-MM-DD', true); return end
    end

    local list = enabledList()
    local out = { '#modes ' .. table.concat(list, ','), '#mode ' .. (list[1] or 'none') }
    local cycle = math.max(1, math.min(7, tonumber(SKIN:GetVariable('cycleInput')) or 2))
    out[#out + 1] = '#cycle ' .. cycle
    if base ~= '' then out[#out + 1] = '#base ' .. base end
    for i = 1, 7 do
        local nm = SKIN:GetVariable('n' .. i) or ''
        local tx = SKIN:GetVariable('t' .. i) or ''
        if nm ~= '' then out[#out + 1] = i .. '\t' .. nm .. '\t' .. tx end
    end
    local function flat(v) return (tostring(v or ''):gsub('[\r\n]+', ' ')) end
    out[#out + 1] = '#interval ' .. math.max(1, tonumber(SKIN:GetVariable('intervalInput')) or 7)
    out[#out + 1] = '#tname ' .. (SKIN:GetVariable('tnameInput') or '')
    out[#out + 1] = '#ttext ' .. flat(SKIN:GetVariable('ttextInput'))
    out[#out + 1] = '#dday ' .. math.max(1, math.min(31, tonumber(SKIN:GetVariable('ddayInput')) or 1))
    out[#out + 1] = '#dname ' .. (SKIN:GetVariable('tnameInput') or '')
    out[#out + 1] = '#dtext ' .. flat(SKIN:GetVariable('ttextInput'))
    wr(AUTO, table.concat(out, '\r\n') .. '\r\n')
    SKIN:Bang('!CommandMeasure', 'NoteLua', 'reloadAuto()', 'FatFishNote')
    SKIN:Bang('!CommandMeasure', 'NoteLua', 'clearAllSkips()', 'FatFishNote')
    SKIN:Bang('!Refresh', 'FatFishNote')
    status(#list > 0 and ('已保存：' .. table.concat(list, ' + ')) or '已保存：未启用任何模式')
end

function preset(i)
    local p = PRESETS[i]
    if not p then return end
    pcall(resolvePaths)
    setVar('cityInput', p[1]); setText('CityInput', p[1])
    wr(CITY, p[1] .. '|' .. p[2] .. '|' .. p[3] .. '\r\n')
    paintPresets()
    SKIN:Bang('!CommandMeasure', 'WeatherLua', "lookup('" .. p[1] .. "')", 'FatFishNote')
    SKIN:Bang('!Refresh', 'FatFishNote')
    status('城市已切换为 ' .. p[1])
end

function cityResult(ok)
    local name = tostring(SKIN:GetVariable('cityInput') or '')
    if ok then
        pcall(resolvePaths)
        setVar('cityInput', name); setText('CityInput', name)
        paintPresets()
        status('已保存：' .. name .. '（已解析城市坐标）')
    else
        status('未找到该城市：' .. name .. '，试试加“市 / 县”再查', true)
    end
end

function saveCity()
    local name = tostring(SKIN:GetVariable('cityInput') or ''):gsub('^%s+', ''):gsub('%s+$', '')
    if name == '' then status('请输入城市名', true); return end
    pcall(resolvePaths)
    local la, lo = nil, nil
    for _, p in ipairs(PRESETS) do
        if p[1] == name then la, lo = tostring(p[2]), tostring(p[3]) end
    end
    paintPresets()
    if la then
        -- built-in preset: coordinates are known, write and reload the board directly
        wr(CITY, name .. '|' .. la .. '|' .. lo .. '\r\n')
        SKIN:Bang('!Refresh', 'FatFishNote')
        status('已保存并刷新：' .. name)
    else
        -- custom city: let WeatherLua geocode first; it writes city.txt only after
        -- valid coordinates are resolved (never persist the old 0,0 placeholder),
        -- then reports back through cityResult().
        SKIN:Bang('!SetVariable', 'cityFromSettings', '1', 'FatFishNote')
        SKIN:Bang('!CommandMeasure', 'WeatherLua', "lookup('" .. name .. "')", 'FatFishNote')
        status('正在解析城市：' .. name .. '…')
    end
end

-- ---------- skland toggle ----------
function toggleSkland()
    readSkland()
    if not skConfigured then status('未配置 skland.local.txt，无法开启', true); return end
    skOn = not skOn
    writeSklandOn(skOn)
    skPaint()
    SKIN:Bang('!UpdateMeter', '*'); SKIN:Bang('!Redraw')
    if skOn then
        SKIN:Bang('!CommandMeasure', 'SklandSignLua', 'tick()', 'FatFishNote')
        status('森空岛签到已开启；今日签到会自动导入')
    else
        status('森空岛签到已关闭；只停后续运行/导入')
    end
end

function skRun()
    readSkland()
    if not skConfigured then status('未配置 skland.local.txt', true); return end
    if not skOn then status('签到开关已关闭，请先打开右上角开关', true); return end
    if skBusy then return end
    skBusy = true
    SKIN:Bang('!CommandMeasure', 'SklandSignLua', 'tick()', 'FatFishNote')
    status('已触发签到检测，结果会写入今天便签')
    SKIN:Bang('!CommandMeasure', 'RefillTimer', 'Execute 1')
    skBusy = false
end

-- ---------- boot / TextEdit refill ----------
function refill()
    setText('CityInput', SKIN:GetVariable('cityInput') or '')
    setText('BaseInput', SKIN:GetVariable('baseInput') or '')
    setText('IntervalInput', SKIN:GetVariable('intervalInput') or '')
    setText('TNameInput', SKIN:GetVariable('tnameInput') or '')
    setText('TTextInput', SKIN:GetVariable('ttextInput') or '')
    setText('DDayInput', SKIN:GetVariable('ddayInput') or '1')
    for i = 1, 7 do setText('NBox' .. i, SKIN:GetVariable('n' .. i) or ''); setText('TBox' .. i, SKIN:GetVariable('t' .. i) or '') end
end

function refill2()
    local cv = tostring(SKIN:GetVariable('cycleInput') or '')
    if cv == '' then cv = '2' end
    setText('CycleInput', cv)
    setText('BaseInput', SKIN:GetVariable('baseInput') or '2026-01-01')
    setText('CityInput', SKIN:GetVariable('cityInput') or '')
end

function boot()
    loadPal()
    pcall(resolvePaths)
    local c = lines(rd(CITY) or '')
    local name = '北京'
    if c[1] then name = c[1]:match('^([^|]+)') or name end
    setVar('cityInput', name); setText('CityInput', name)

    local ls = lines(rd(AUTO) or '')
    local cycle, base, interval, tn, tx = 2, '2026-01-01', 7, '交周报', '整理本周进度并发给组长'
    local rules = {}
    for _, l in ipairs(ls) do
        local m = l:match('^#mode%s+(%w+)')
        local cy = l:match('^#cycle%s+(%d+)')
        local b = l:match('^#base%s+([%d%-]+)')
        local iv = l:match('^#interval%s+(%d+)')
        local n1 = l:match('^#tname%s+(.+)$')
        local t1 = l:match('^#ttext%s+(.+)$')
        local mds = l:match('^#modes%s+([%a,]+)')
        if mds then
            for _, k in ipairs(MODE_KEYS) do modeOn[k] = false end
            for one in mds:gmatch('[^,]+') do if modeOn[one] ~= nil then modeOn[one] = true end end
        end
        if m then mode = m end
        if cy then cycle = tonumber(cy) end
        if b then base = b end
        if iv then interval = tonumber(iv) end
        if n1 then tn = n1 end
        if t1 then tx = t1 end
        local idx, nm, txt = l:match('^(%d+)\t([^\t]*)\t(.*)$')
        if idx then rules[tonumber(idx)] = { nm, txt } end
    end
    if not rules[1] then rules = { { '订货', '确认下单数量' }, { '到货', '核对到货清单' } } end
    setVar('baseInput', base); setText('BaseInput', base)
    setVar('cycleInput', tostring(cycle)); setText('CycleInput', tostring(cycle))
    setVar('intervalInput', tostring(interval)); setText('IntervalInput', tostring(interval))
    setVar('tnameInput', tn); setText('TNameInput', tn)
    setVar('ttextInput', tx); setText('TTextInput', tx)
    for i = 1, 7 do
        local r = rules[i]
        local nm = r and r[1] or ''
        local txt = r and r[2] or ''
        setVar('n' .. i, nm); setVar('t' .. i, txt); setText('NBox' .. i, nm); setText('TBox' .. i, txt)
    end
    if not (mode == 'cycle' or mode == 'interval' or mode == 'date' or mode == 'monthly') then mode = 'cycle' end
    panelMode = mode
    readSkland()
    readHints()
    local pending = lines(rd(TABFLAG) or '')
    currentTab = (pending[1] == 'help') and 'help' or 'weather'
    if pending[1] == 'help' then wr(TABFLAG, '') end
    paintTabs()
    applyTab()
    SKIN:Bang('!CommandMeasure', 'RefillTimer', 'Execute 2')
    status('已载入：' .. name .. ' / ' .. (mode == 'cycle' and (cycle .. ' 天循环') or (mode == 'monthly' and '月内循环' or (interval .. ' 天间隔'))))
end

function syncVar(k, v)
    v = tostring(v or '')
    -- The 正文 editor is a wrapped TextEdit; auto-note records are single-line,
    -- so any soft/hard line breaks are flattened to spaces before storing.
    if k == 'ttextInput' then v = v:gsub('[\r\n]+', ' ') end
    SKIN:Bang('!SetVariable', k, v)
    if k == 'cycleInput' and currentTab == 'auto' then
        local n = tonumber(v)
        if n then showRows(n); applyPanel() end
    end
end
