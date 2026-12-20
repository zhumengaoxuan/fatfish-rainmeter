function log(m) SKIN:Bang('!Log', 'PICK ' .. tostring(m), 'Notice') end

local function resDir()
    return SKIN:GetVariable('CURRENTPATH') .. '..\\@Resources\\'
end

local function readFile(p)
    local f = io.open(p, 'rb')
    if not f then return nil end
    local d = f:read('*a'); f:close(); return d
end

local function writeFile(p, s)
    local f = io.open(p, 'wb')
    if not f then return false end
    f:write(s); f:close(); return true
end

local function setOpt(n, k, v) SKIN:Bang('!SetOption', n, k, tostring(v)) end

local NAMES = {}
local TARGET, CUR, CURTHEME, LOCKED = 0, nil, 1, nil
local HOVER = nil

local SWATCH = { '94,196,168', '179,150,245', '116,166,248', '242,185,110' }
local function loadSwatches(d)
    for k = 1, 4 do
        local v = d and d:match('#sw' .. k .. '%s+([%d,%s]+)')
        if v then SWATCH[k] = (v:gsub('%s', '')) end
    end
end

function loadList()
    NAMES = {}
    local d = readFile(resDir() .. 'img\\list.txt') or ''
    for line in d:gmatch('[^\r\n]+') do
        local n = line:match('^%s*(.-)%s*$')
        if n ~= '' then NAMES[#NAMES + 1] = n end
    end
    if #NAMES == 0 then
        NAMES = { 'happy', 'note', 'cat', 'rice', 'snack', 'dance',
                  'dove', 'flute', 'gift', 'leaves', 'pumpkin', 'snowman' }
    end
end

local function themeVar(k, suffix, fallback)
    return SKIN:GetVariable('Card' .. k .. suffix) or fallback
end
local function accent() return SWATCH[CURTHEME] or SWATCH[1] end
local function themeHead() return themeVar(CURTHEME, 'Head', '229,243,239,245') end

local function boxShape(k, state)
    local ac = accent()
    if state == 'active' then
        return 'Rectangle 0,0,66,66,12 | Fill Color ' .. ac .. ',36 | StrokeWidth 2 | Stroke Color ' .. ac .. ',255'
    elseif state == 'hover' then
        return 'Rectangle 0,0,66,66,12 | Fill Color ' .. ac .. ',20 | StrokeWidth 1.4 | Stroke Color ' .. ac .. ',175'
    end
    return 'Rectangle 0,0,66,66,12 | Fill Color 9,15,22,110 | StrokeWidth 1 | Stroke Color ' .. ac .. ',72'
end

local function gvString(ac)
    local stops = { { 0.0, 0 }, { 0.07, 8 }, { 0.15, 18 }, { 0.23, 34 }, { 0.29, 54 }, { 0.33, 68 },
                    { 0.38, 84 }, { 0.415, 95 }, { 0.445, 64 }, { 0.50, 48 }, { 0.58, 30 }, { 0.667, 17 },
                    { 0.78, 8 }, { 0.89, 3 }, { 1.0, 0 } }
    local out = { '270' }
    for _, s in ipairs(stops) do out[#out + 1] = ac .. ',' .. s[2] .. ' ; ' .. s[1] end
    return table.concat(out, ' | ')
end

local function styleButtons()
    local ac = accent()
    local head = themeHead()
    local noneActive = (CUR == nil or CUR == '')
    setOpt('BtnScanBg', 'Shape', 'Rectangle 0,0,104,32,9 | Fill Color 9,15,22,140 | StrokeWidth 1 | Stroke Color ' .. ac .. ',140')
    setOpt('BtnScan', 'FontColor', head)
    if noneActive then
        setOpt('BtnNoneBg', 'Shape', 'Rectangle 0,0,76,32,9 | Fill Color ' .. ac .. ',34 | StrokeWidth 1.2 | Stroke Color ' .. ac .. ',230')
        setOpt('BtnNone', 'FontColor', head)
    else
        setOpt('BtnNoneBg', 'Shape', 'Rectangle 0,0,76,32,9 | Fill Color 9,15,22,110 | StrokeWidth 1 | Stroke Color 255,255,255,30')
        setOpt('BtnNone', 'FontColor', '224,232,242,235')
    end
    for _, m in ipairs({ 'BtnScanBg', 'BtnScan', 'BtnNoneBg', 'BtnNone' }) do SKIN:Bang('!UpdateMeter', m) end
end

-- All theme-dependent styling for the picker (glass tint, bar, glow, border, buttons).
local function applyAccent()
    local k = CURTHEME
    local ac = accent()
    local head = themeHead()
    local bg = themeVar(k, 'Bg', '24,58,54,215')
    local stroke = themeVar(k, 'Stroke', ac .. ',85')
    setOpt('PickTint', 'Shape', 'Rectangle 0,0,328,420,16 | Fill Color ' .. bg .. ' | StrokeWidth 0')
    setOpt('PickBar', 'Shape', 'Rectangle 40,-4,248,9,4.5 | Fill Color ' .. ac .. ',255 | StrokeWidth 0')
    setOpt('PickDot', 'Shape', 'Ellipse 22,26,3 | Fill Color ' .. ac .. ',255 | StrokeWidth 0')
    setOpt('PickBorder', 'Shape', 'Rectangle 0,0,328,420,16 | Fill Color 0,0,0,0 | StrokeWidth 1.2 | Stroke Color ' .. stroke)
    setOpt('PickGlowMask', 'Shape', 'Rectangle 0,0,268,36,18 | Fill LinearGradient GH | StrokeWidth 0')
    setOpt('PickGlow', 'GV', gvString(ac))
    setOpt('PickGlow', 'Shape', 'Rectangle 0,0,268,36,18 | Fill LinearGradient GV | StrokeWidth 0')
    setOpt('LockPill', 'Shape', 'Rectangle 0,0,72,22,11 | Fill Color 8,15,18,140 | StrokeWidth 1 | Stroke Color ' .. ac .. ',110')
    setOpt('LockBtn', 'FontColor', head)
    setOpt('PickTitle', 'FontColor', '244,246,251,255')
    setOpt('BtnClose', 'FontColor', '220,228,244,210')
    setOpt('SwLabel', 'FontColor', '190,200,220,215')
    setOpt('PaletteHint', 'FontColor', '190,200,220,180')
    setOpt('PickHint', 'FontColor', '190,200,220,185')
    setOpt('SwCheck', 'FontColor', '255,255,255,245')
    setOpt('PickCheckBg', 'Shape', 'Ellipse 8,8,8 | Fill Color ' .. ac .. ',255 | StrokeWidth 0')
    styleButtons()
    for _, m in ipairs({ 'PickTint', 'PickBar', 'PickDot', 'PickBorder', 'PickGlow', 'PickGlowMask', 'LockPill', 'LockBtn',
                         'PickTitle', 'BtnClose', 'SwLabel', 'PaletteHint', 'PickHint', 'SwCheck', 'PickCheckBg' }) do
        SKIN:Bang('!UpdateMeter', m)
    end
    SKIN:Bang('!Redraw')
end

function renderSwatch()
    for k = 1, 4 do
        local on = (k == CURTHEME)
        local sx = 55 + (k - 1) * 32
        local rx = 51 + (k - 1) * 32
        setOpt('Sw' .. k, 'X', sx); setOpt('Sw' .. k, 'Y', 55)
        setOpt('Sw' .. k, 'Shape',
            'Ellipse 9,9,9,9 | Fill Color ' .. SWATCH[k] .. ',255 | StrokeWidth 1 | Stroke Color 255,255,255,' .. (on and 70 or 30))
        setOpt('SwRing' .. k, 'X', rx); setOpt('SwRing' .. k, 'Y', 51)
        setOpt('SwRing' .. k, 'Shape',
            'Ellipse 13,13,13,13 | Fill Color 0,0,0,0 | StrokeWidth 2 | Stroke Color ' .. SWATCH[k] .. ',240')
        if on then SKIN:Bang('!ShowMeter', 'SwRing' .. k) else SKIN:Bang('!HideMeter', 'SwRing' .. k) end
        SKIN:Bang('!UpdateMeter', 'Sw' .. k)
        SKIN:Bang('!UpdateMeter', 'SwRing' .. k)
    end
    local cx = 64 + (CURTHEME - 1) * 32
    setOpt('SwCheck', 'X', cx); setOpt('SwCheck', 'Y', 74)
    SKIN:Bang('!ShowMeter', 'SwCheck'); SKIN:Bang('!UpdateMeter', 'SwCheck')
end

function render()
    HOVER = nil
    local curIdx = nil
    for k = 0, 11 do
        local name = NAMES[k + 1]
        if name then
            if name == CUR then curIdx = k end
            setOpt('PickImg' .. k, 'ImageName', resDir() .. 'img\\' .. name .. '.png')
            setOpt('PickBox' .. k, 'Shape', boxShape(k, name == CUR and 'active' or 'normal'))
            SKIN:Bang('!ShowMeter', 'PickBox' .. k)
            SKIN:Bang('!ShowMeter', 'PickImg' .. k)
        else
            SKIN:Bang('!HideMeter', 'PickBox' .. k)
            SKIN:Bang('!HideMeter', 'PickImg' .. k)
        end
        SKIN:Bang('!UpdateMeter', 'PickBox' .. k)
        SKIN:Bang('!UpdateMeter', 'PickImg' .. k)
    end
    if curIdx then
        local tx = 20 + (curIdx % 4) * 74
        local ty = 108 + math.floor(curIdx / 4) * 74
        setOpt('PickCheckBg', 'X', tx + 49); setOpt('PickCheckBg', 'Y', ty + 1)
        setOpt('PickCheckMark', 'X', tx + 57); setOpt('PickCheckMark', 'Y', ty + 9)
        SKIN:Bang('!ShowMeter', 'PickCheckBg'); SKIN:Bang('!ShowMeter', 'PickCheckMark')
        SKIN:Bang('!UpdateMeter', 'PickCheckBg'); SKIN:Bang('!UpdateMeter', 'PickCheckMark')
    else
        SKIN:Bang('!HideMeter', 'PickCheckBg'); SKIN:Bang('!HideMeter', 'PickCheckMark')
    end
    setOpt('PickHint', 'Text', '共 ' .. #NAMES .. ' 张 · 点击贴图立即应用')
    SKIN:Bang('!UpdateMeter', 'PickHint')
    renderSwatch()
    styleButtons()
    SKIN:Bang('!Redraw')
end

function boot()
    local d = readFile(resDir() .. 'ui_state.txt') or ''
    local i = d:match('#imgpick%s+(%d+)') or '?'
    TARGET = tonumber(i) or 0
    local name = d:match('#name%s+([^\r\n]+)') or ''
    local cur = d:match('#img%s+([^\r\n]+)')
    CUR = (cur and cur ~= '-' and cur) or nil
    local lk = d:match('#locked%s+(%d+)')
    LOCKED = (lk == '1')
    if LOCKED then
        SKIN:Bang('!ShowMeter', 'LockPill'); SKIN:Bang('!ShowMeter', 'LockBtn')
    else
        SKIN:Bang('!HideMeter', 'LockPill'); SKIN:Bang('!HideMeter', 'LockBtn')
    end
    local th = tonumber(d:match('#theme%s+(%d+)')) or 1
    if th < 1 or th > 4 then th = 1 end
    CURTHEME = th

    local px, py = d:match('#pos%s+(%d+)%s+(%d+)')
    if px and py then SKIN:Bang('!Move', tonumber(px), tonumber(py)) end
    SKIN:Bang('!ZPos', '1')

    loadList()
    loadSwatches(d)
    applyAccent()
    setOpt('PickTitle', 'Text', '给「' .. (name ~= '' and name or '便签 ' .. i) .. '」选贴图')
    SKIN:Bang('!UpdateMeter', 'PickTitle')
    render()
    log('open note=' .. i .. ' cur=' .. tostring(CUR) .. ' theme=' .. CURTHEME .. ' pool=' .. #NAMES)
end

function hoverIn(k)
    local name = NAMES[k + 1]
    if not name or name == CUR then return end
    HOVER = k
    setOpt('PickBox' .. k, 'Shape', boxShape(k, 'hover'))
    SKIN:Bang('!UpdateMeter', 'PickBox' .. k)
    SKIN:Bang('!Redraw')
end

function hoverOut(k)
    local name = NAMES[k + 1]
    if not name then return end
    if HOVER == k then HOVER = nil end
    setOpt('PickBox' .. k, 'Shape', boxShape(k, name == CUR and 'active' or 'normal'))
    SKIN:Bang('!UpdateMeter', 'PickBox' .. k)
    SKIN:Bang('!Redraw')
end

function pickIdx(k)
    local name = NAMES[k + 1]
    if not name or TARGET < 1 then return end
    writeFile(resDir() .. 'imgpick_result.txt', TARGET .. '\timg:' .. name .. '\r\n')
    CUR = name
    render()
    log('result ' .. TARGET .. ' -> img:' .. name)
end

function pick(name)
    if TARGET < 1 then return end
    writeFile(resDir() .. 'imgpick_result.txt', TARGET .. '\t' .. name .. '\r\n')
    CUR = (name ~= '-' and name) or nil
    render()
    log('result ' .. TARGET .. ' -> ' .. name)
end

function pickTheme(k)
    if TARGET < 1 then return end
    k = tonumber(k) or 1
    if k < 1 or k > 4 then return end
    writeFile(resDir() .. 'imgpick_result.txt', TARGET .. '\ttheme:' .. k .. '\r\n')
    CURTHEME = k
    applyAccent()
    render()
    SKIN:Bang('!Redraw')
    log('result ' .. TARGET .. ' -> theme:' .. k)
end

function unlock()
    if TARGET < 1 then return end
    writeFile(resDir() .. 'imgpick_result.txt', TARGET .. '\tlock:0\r\n')
    LOCKED = false
    SKIN:Bang('!HideMeter', 'LockPill')
    SKIN:Bang('!HideMeter', 'LockBtn')
    SKIN:Bang('!Redraw')
    log('unlock ' .. TARGET)
end

function rescan()
    SKIN:Bang('["wscript.exe" "#@#run_hidden.vbs" "#@#img.ps1"]')
    log('rescan started')
end

function close()
    local f = io.open(resDir() .. 'ui_state.txt', 'wb')
    if f then f:write('#open 0\r\n'); f:close() end
    SKIN:Bang('!DeactivateConfig')
end
