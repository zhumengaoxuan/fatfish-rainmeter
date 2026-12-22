--[[
  ◊¯±Íø⁄æ∂£∫±æŒƒº˛À˘”–Œª÷√∂º «°∏◊Û…œΩ«°π£ªslotPos() ∑µªÿ◊Û…œΩ«£¨
   Û±Í°˙––∫≈±ÿ–Î”√ floor((y-header)/pitch)+1£¨≤ª“™ +0.5£®ƒ« «"≤ÂµΩ±ﬂΩÁ"µƒ”Ô“Â£¨
  ª·»√ Û±Í‘⁄±æ––œ¬∞Î≤ø ±≈–µΩœ¬“ª––£©°£≥£◊§«¯ fixedSlotAt() ∑µªÿµƒ «°∏ ˝◊ÈŒª°π£¨
  ª≠‘§¿¿øÚ“™ºıªÿ FIXUI.scroll°£œÍº˚ æ≠—È◊‹∏Ÿ °Ï5.4°£

FatFishNote / Note.lua
∑÷«¯£®◊‘…œ∂¯œ¬£©£∫
  1. ≥£¡ø”Îπ§æﬂ        num/clamp/rnd/clean/dateAdd/dateDiff/readFile
  2.  ˝æ›≤„            parse/serialize/writeAll/insertAt/autoGen/autoWrite/reloadNotes
  3. ≤ºæ÷              metrics/buildColumns/slotPos/layout
  4. ø®∆¨”Î÷˜Ã‚        cardShape/updateCard/ring/placeSwatches/setCardTheme
  5. ≈‹¬Ìµ∆”ÎÃÏ∆¯      marqueeApply/marqueeAdvance/relayoutWeather
  6. Õœ◊ß              beginDrag/beginNewDrag/drag/drop/showGhost
  7. ±‡º≠              openBox/edit/rename/commit/cancel
  8.  ’≤ÿø‚            favLoad/favRender/favDragStart/dragFav/favDrop/favRestore/favDelete
  9. √¸¡Ó––Ω”ø⁄        autoDump/autoWrite/reloadAuto/reloadNotes/favCount µ»£®Õ‚≤øµ˜”√£¨Œ…æ£©
‘º∂®£∫ini ¿ÔÕ®π˝ !CommandMeasure µ˜”√µƒ∫Ø ˝∂º «»´æ÷∫Ø ˝£ªlocal ∫Ø ˝÷ª‘⁄Œƒº˛ƒ⁄ø…º˚°£
]]

-- FatFishNote.lua v3 °™°™ ¡–=»’∆⁄ / ∑≠“≥ / ÷˜Ã‚ / AI µº»Î / »’ÃÏ∆¯
local MAXN = 30
local B_CARD_W, B_GAP_X, B_MARGIN, B_HEADER, B_GAP_Y, B_BOTTOM, B_CARD_H = 240, 24, 22, 104, 8, 22, 124
local MAX_COLS = 6
local PAGE_MAX = 4
local SCALE_MIN, SCALE_MAX = 0.6, 2.5
-- Êó•ÂéÜÊï∞Â≠óÔºöÂèØËßÅÂ≠óÂΩ¢‰∏≠ÂøÉÁõ∏ÂØπ CenterCenter ÈîöÁÇπÁöÑÁ∫µÂêëÂÅèÁßªÔºàpxÔºâÔºåÊú¨Êú∫ Microsoft YaHei UI Êåâ FontSize ÂÆûÊµãÔºà5..20Ôºâ„ÄÇ
local GLYPH_DY = { [5]=0.5, [6]=0, [7]=-0.5, [8]=-1, [9]=-0.5, [10]=0, [11]=-0.5, [12]=0, [13]=-0.5, [14]=-1, [15]=-1.5, [16]=-1, [17]=-1, [18]=-1.5, [19]=-0.5, [20]=-2.5 }
--  ˝æ›Œƒº˛∑≈‘⁄∆§∑Ùµƒ @Resources œ¬£¨∏˙ÀÊ∞≤◊∞Œª÷√£®≤ª‘Ÿ–¥À¿ œµÕ≥¡Ÿ ±ƒø¬º£©
local MAIN, BAK, AIIN, MAIN_ALT, BAK_ALT, AI_ALT

-- ===== —’…´À„∑®£®2026-11-27£©£∫¡¡∂» / ∂‘±»∂» / ªÏ…´ =====
local function clamp255(v) return math.max(0, math.min(255, math.floor(v + 0.5))) end
local function c255(v) return math.max(0, math.min(1, v)) end

function hexToRgb(hex)
    hex = tostring(hex or ''):gsub('#', '')
    if #hex == 3 then
        hex = hex:sub(1,1)..hex:sub(1,1)..hex:sub(2,2)..hex:sub(2,2)..hex:sub(3,3)..hex:sub(3,3)
    end
    return tonumber(hex:sub(1,2), 16) or 0, tonumber(hex:sub(3,4), 16) or 0, tonumber(hex:sub(5,6), 16) or 0
end

function rgbToHex(r, g, b)
    return string.format('%02X%02X%02X', clamp255(r), clamp255(g), clamp255(b))
end

function rgbToHsl(r, g, b)
    r, g, b = r / 255, g / 255, b / 255
    local mx, mn = math.max(r, g, b), math.min(r, g, b)
    local h, s, l = 0, 0, (mx + mn) / 2
    if mx ~= mn then
        local d = mx - mn
        s = l > 0.5 and d / (2 - mx - mn) or d / (mx + mn)
        if mx == r then h = (g - b) / d + (g < b and 6 or 0)
        elseif mx == g then h = (b - r) / d + 2
        else h = (r - g) / d + 4 end
        h = h / 6
    end
    return h, s, l
end

function hslToRgb(h, s, l)
    local r, g, b
    if s == 0 then r, g, b = l, l, l
    else
        local function hue2rgb(p, q, t)
            if t < 0 then t = t + 1 elseif t > 1 then t = t - 1 end
            if t < 1/6 then return p + (q - p) * 6 * t
            elseif t < 1/2 then return q
            elseif t < 2/3 then return p + (q - p) * (2/3 - t) * 6
            else return p end
        end
        local q = l < 0.5 and l * (1 + s) or l + s - l * s
        local p = 2 * l - q
        r = hue2rgb(p, q, h + 1/3)
        g = hue2rgb(p, q, h)
        b = hue2rgb(p, q, h - 1/3)
    end
    return r * 255, g * 255, b * 255
end

-- ¡¡∂»µ˜’˚£®2026-11-27 ∏ƒ£©£∫≤ª‘Ÿ÷ª∂Ø HSL µƒ L£¨∂¯ «”Î∞◊/∫⁄ªÏ…´
-- amount ’˝ = œÚ∞◊ªÏ£®Ã·¡¡ + Ωµ±•∫Õ£©£¨∏∫ = œÚ∫⁄ªÏ£®—π∞µ + Ωµ±•∫Õ£©
-- ’‚—˘∫Ï/¿∂µ»∏ﬂ±•∫Õ…´≤ªª·”ÎÕ¨…´œ‡µƒ∏ﬂ∂‘±»±ÍÃ‚"»⁄Œ™“ªÃÂ"
function adjustLightness(hex, amount)
    amount = amount or 0
    if amount >= 0 then
        return mixColor(hex, 'FFFFFF', math.min(1, amount))
    else
        return mixColor(hex, '000000', math.min(1, -amount))
    end
end

-- ∂‘±»∂»µ˜’˚£∫factor >1 Ã·∏ﬂ£¨<1 ΩµµÕ£®œÚ 128 ¿≠…ÏªÚ ’Àı£©
function adjustContrast(hex, factor)
    local r, g, b = hexToRgb(hex)
    local function f(v) return (v - 128) * factor + 128 end
    return rgbToHex(f(r), f(g), f(b))
end

-- ªÏ…´£∫ratio 0..1£®œÚ target øø¬££©
function mixColor(hex, targetHex, ratio)
    local r1, g1, b1 = hexToRgb(hex)
    local r2, g2, b2 = hexToRgb(targetHex)
    ratio = c255(ratio or 0.5)
    return rgbToHex(r1 + (r2 - r1) * ratio, g1 + (g2 - g1) * ratio, b1 + (b2 - b1) * ratio)
end

-- ±„Ω›£∫Ã·¡¡/—π∞µ£®ºÚ–¥£©
-- ∂‘±»∂»µ˜’˚£®÷±Ω”Ω” ‹ "r,g,b" ◊÷∑˚¥Æ£¨∑µªÿ "r,g,b"£©
function adjustContrastRgb(rgbStr, factor)
    local r, g, b = tostring(rgbStr):match('(%d+),%s*(%d+),%s*(%d+)')
    if not r then return rgbStr end
    r, g, b = tonumber(r), tonumber(g), tonumber(b)
    local function f(v) return (v - 128) * factor + 128 end
    return string.format('%d,%d,%d', clamp255(f(r)), clamp255(f(g)), clamp255(f(b)))
end
-- ªÏ∞◊£®Ω” ‹ "r,g,b" ªÚ hex£¨∑µªÿ "r,g,b"£©
-- ª•≤π…´£®…´œ‡ +180°„£¨Ω” ‹ "r,g,b" ªÚ hex£¨∑µªÿ "r,g,b"£©
function compRgb(rgbOrHex)
    local hex
    if tostring(rgbOrHex):find(',') then
        local r, g, b = tostring(rgbOrHex):match('(%d+),%s*(%d+),%s*(%d+)')
        hex = rgbToHex(tonumber(r), tonumber(g), tonumber(b))
    else
        hex = tostring(rgbOrHex)
    end
    local r, g, b = hexToRgb(hex)
    local h, s, l = rgbToHsl(r, g, b)
    h = (h + 0.5) % 1.0
    local r2, g2, b2 = hslToRgb(h, s, l)
    return string.format('%d,%d,%d', clamp255(r2), clamp255(g2), clamp255(b2))
end
function lightenRgb(rgbOrHex, amount, alpha)
    local hex
    if tostring(rgbOrHex):find(',') then
        local r, g, b = tostring(rgbOrHex):match('(%d+),%s*(%d+),%s*(%d+)')
        hex = rgbToHex(tonumber(r), tonumber(g), tonumber(b))
    else
        hex = tostring(rgbOrHex)
    end
    return hexToRgbStr(lighten(hex, amount or 0.2), alpha)
end
function lighten(hex, amount) return adjustLightness(hex, amount or 0.15) end
function darken(hex, amount) return adjustLightness(hex, -(amount or 0.15)) end
-- ◊™ "r,g,b" –Œ Ω£®Rainmeter ÃÓ≥‰…´£©
function hexToRgbStr(hex, alpha)
    local r, g, b = hexToRgb(hex)
    if alpha then return string.format('%d,%d,%d,%d', r, g, b, alpha) end
    return string.format('%d,%d,%d', r, g, b)
end
function resDir()
    local base = tostring(SKIN and SKIN:GetVariable('CURRENTPATH') or '')
    if base == '' then base = tostring(SKIN:GetVariable('PROGRAMPATH') or '') end
    return base .. '@Resources\\'
end

local function resolvePaths()
    local d = resDir()
    MAIN = d .. 'notes.txt'
    BAK = d .. 'notes.bak'
    AIIN = d .. 'ai_drop.txt'
    MAIN_ALT = d .. 'notes_alt.txt'
    BAK_ALT = d .. 'notes_alt.bak'
    AI_ALT = d .. 'ai_drop_alt.txt'
end

pcall(resolvePaths)

local POOL = { '°Ô', '°Ù', '°Ò', '°¯', '°Ó', '°Û', '°', '°˜', '°ˆ', '°ı', '°Ú', '°˘' }
local WEEK = { '÷‹»’', '÷‹“ª', '÷‹∂˛', '÷‹»˝', '÷‹Àƒ', '÷‹ŒÂ', '÷‹¡˘' }
local namePtr = 1
local autoskips = {}
local booted = false

THEMES = {
    -- B1 ¿∂£®÷˜…´£¨∂‘”¶–°»À…Ó¿∂£©
    { g1 = '180 | 22,30,56,220;0 | 34,50,90,220;0.55 | 30,62,104,220;1',
      g2 = '180 | 30,40,72,245;0 | 48,66,114,245;0.55 | 38,80,130,245;1',
      card = '20,50,60,240', stroke = '101,220,213,55', accent = '101,220,213', head = '217,255,244,204' },
    -- B2 «‡£®–°»À∑¢…´∏ﬂπ‚£©
    { g1 = '180 | 14,38,42,220;0 | 22,62,66,220;0.55 | 20,76,74,220;1',
      g2 = '180 | 18,48,52,245;0 | 30,84,86,245;0.55 | 24,98,94,245;1',
      card = '28,40,70,240', stroke = '110,160,255,55', accent = '110,160,255', head = '220,232,250,204' },
    -- B3 ◊œ£®∞—¿∂°˙«‡µƒ”µº∑≥≈ø™£©
    { g1 = '180 | 30,28,62,220;0 | 46,44,96,220;0.55 | 40,56,110,220;1',
      g2 = '180 | 40,38,78,245;0 | 62,58,120,245;0.55 | 52,72,136,245;1',
      card = '40,32,70,240', stroke = '160,130,255,55', accent = '160,130,255', head = '230,225,250,204' },
    -- B4 √µ£®»˘∫Ï£¨∏¯¥˝∞Ï/Ã·–—”√£©
    { g1 = '180 | 48,30,44,220;0 | 76,44,58,220;0.55 | 84,52,52,220;1',
      g2 = '180 | 62,38,52,245;0 | 100,56,70,245;0.55 | 108,64,62,245;1',
      card = '60,42,28,240', stroke = '240,170,110,55', accent = '240,170,110', head = '250,235,220,204' },
}

-- Õ≥“ª≈‰…´£®÷µ¿¥◊‘ @Resources\theme-colors.inc£¨boot  ±‘ÿ»Î£©
C = {
    text = '235,238,245', textDim = '220,215,240', accent = '176,158,255',
    accentBlue = '120,220,255', buttonBg = '72,87,150',
    cardBg = '28,38,70', cardBg2 = '44,49,74', white = '255,255,255',
}
function loadPalette()
    C.text = SKIN:GetVariable('TextMain') or C.text
    C.textDim = SKIN:GetVariable('TextDim') or C.textDim
    C.accent = SKIN:GetVariable('Accent') or C.accent
    C.accentBlue = SKIN:GetVariable('AccentBlue') or C.accentBlue
    C.buttonBg = SKIN:GetVariable('ButtonBg') or C.buttonBg
    C.cardBg = SKIN:GetVariable('CardBg') or C.cardBg
    C.cardBg2 = SKIN:GetVariable('CardBg2') or C.cardBg2
    C.white = SKIN:GetVariable('LineWhite') or C.white
    local function gv(k, d) return SKIN:GetVariable(k) or d end
    for ci = 1, 4 do
        local th = THEMES[ci]
        if th then
            th.card = gv('Card' .. ci .. 'Bg', th.card)
            th.stroke = gv('Card' .. ci .. 'Stroke', th.stroke)
            th.accent = gv('Card' .. ci .. 'Accent', th.accent)
            th.head = gv('Card' .. ci .. 'Head', th.head)
        end
    end
end
notes = {}
count = 0
cols = 2
local gridRows = 1
scale = 1.0
local page = 0
theme = 1
local sel = -1
local editIdx = -1
local editMode = 0
local dragIdx = -1
local dragTo = 1
local dragRawRow = nil
local grabDX, grabDY = 0, 0
local ghostX, ghostY = 0, 0
local pending = false
pressMX, pressMY = nil, nil   -- ∞¥œ¬ ±µƒø®∆¨ƒ⁄◊¯±Í£®»´æ÷£∫local “—µΩ 200 …œœﬁ£©
local downX, downY = 0, 0
local pitch, cardH = 0, 0; rows = 1
local scaling = false
local lastGrid = ''
local dragNew = false
local newGrabDX, newGrabDY = 0, 0
local scaleStart, scaleDownX, scaleDownY = 1, 0, 0
local hintValid = true
local baseDate = ''
local colLists = {}
local toloday = ''

local function num(k) return tonumber(SKIN:GetVariable(k)) or 0 end
function clamp(v, lo, hi) if v < lo then return lo elseif v > hi then return hi else return v end end
function rnd(v) return math.floor(v + 0.5) end

function clean(s)
    s = tostring(s or '')
    s = s:gsub('[\r\n\t]', ' ')
    s = s:gsub('"', '')
    if #s > 300 then s = s:sub(1, 300) end
    return s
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
local function cleanName(s)
    s = tostring(s or '')
    s = s:gsub('[\r\n\t]', ' ')
    s = s:gsub('"', '')
    s = s:gsub('^%s+', ''):gsub('%s+$', '')
    if s == '' then return '' end
    return cutChars(s, 12)
end

function todayStr() return os.date('%Y-%m-%d') end
local function dateAdd(str, n)
    local y, m, d = str:match('(%d+)-(%d+)-(%d+)')
    if not y then return str end
    return os.date('%Y-%m-%d', os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12 }) + n * 86400)
end
local function dateDiff(a, b)
    local ay, am, ad = a:match('(%d+)-(%d+)-(%d+)')
    local by, bm, bd = b:match('(%d+)-(%d+)-(%d+)')
    if not ay or not by then return 0 end
    local ta = os.time({ year = tonumber(ay), month = tonumber(am), day = tonumber(ad), hour = 12 })
    local tb = os.time({ year = tonumber(by), month = tonumber(bm), day = tonumber(bd), hour = 12 })
    return math.floor((tb - ta) / 86400 + 0.5)
end
local function dateLabel(str)
    local y, m, d = str:match('(%d+)-(%d+)-(%d+)')
    if not y then return str end
    local t = os.date('*t', os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12 }))
    return string.format('%d/%d', t.month, t.day)
end

local function path()
    local p = SELF:GetOption('NotesPath')
    if not p or p == '' then p = MAIN end
    if not p then pcall(resolvePaths); p = MAIN end
    return p
end
function setOpt(meter, opt, val) SKIN:Bang('!SetOption', meter, opt, tostring(val)) end
function show(m) SKIN:Bang('!ShowMeter', m) end
function hide(m)
    SKIN:Bang('!HideMeter', m)
    if m == 'DropHint' then
        -- a hidden zero-size meter still contributes its X/Y to DynamicWindowSize;
        -- park it so the board can shrink back after a drag
        setOpt('DropHint', 'X', -500); setOpt('DropHint', 'Y', -500)
        SKIN:Bang('!UpdateMeter', 'DropHint')
    end
end
local function log(s, lvl) SKIN:Bang('!Log', s, lvl or 'Notice') end

function readFile(p)
    -- ÷ª∂¡¥´»Îµƒ¬∑æ∂£¨æ¯≤ªªÿÕÀµΩ notes.txt£®‘¯µº÷¬∞—±„«©ƒ⁄»›µ±≥… AI ±„«©µº»Î£©
    if not p then return nil end
    local f = io.open(p, 'rb')
    if not f then return nil end
    local d = f:read('*a'); f:close()
    return d
end
local function readAll()
    local d = readFile(path())
    if not d then d = readFile(MAIN_ALT) end
    return d
end
local function readBak()
    local d = readFile(BAK)
    if not d then d = readFile(BAK_ALT) end
    return d
end

local function usedName(n)
    for i = 1, count do if notes[i] and notes[i].name == n then return true end end
    return false
end
local function defaultName()
    for _ = 1, #POOL * 2 do
        local n = POOL[namePtr]
        namePtr = namePtr % #POOL + 1
        if not usedName(n) then return n end
    end
    return POOL[1]
end

local function serialize()
    local body = '#FatFishNote v3\r\n'
    local rw = math.max(1, rows or 1)
    body = body .. string.format('#grid cols=%d rows=%d scale=%.2f\r\n', cols, rw, scale)
    body = body .. string.format('#theme %d\r\n#page %d\r\n', theme, page)
    for d in pairs(autoskips) do
        local base, nm = d:match('^(%d%d%d%d%-%d%d%-%d%d)|(.*)$')
        if base then body = body .. '#autoskip ' .. base .. '\t' .. nm .. '\r\n'
        else body = body .. '#autoskip ' .. d .. '\r\n' end
    end
    for i = 1, count do
        local n = notes[i]
        body = body .. n.date .. '\t' .. clean(n.name) .. '\t' .. clean(n.text) .. '\t' .. ((n.src == 'ai' and 'ai') or (n.src == 'auto' and 'auto') or 'user') .. '\t' .. tostring(clamp(tonumber(n.theme) or 1, 1, 4)) .. (n.pin and '\t1' or ((n.img or n.locked) and '\t' or ''))
            .. (n.img and ('\t' .. n.img) or ((n.locked) and '\t' or ''))
            .. (n.locked and '\t1' or '') .. '\r\n'
    end
    return body
end

local function writeRaw(body)
    local f = io.open(path(), 'wb')
    if not f then f = io.open(MAIN_ALT, 'wb') end
    if not f then return false end
    f:write(body); f:close()
    return true
end

-- «Â¿Ì≥¨π˝ 5 ÃÏµƒº«¬º£®ΩÒÃÏ-4 ÷Æ«∞£©
local function prune()
    local cut = dateAdd(todayStr(), -4)
    local removed, kept = 0, {}
    for i = 1, #notes do
        if notes[i].pin or (notes[i].date and notes[i].date >= cut) then
            kept[#kept + 1] = notes[i]
        else
            removed = removed + 1
        end
    end
    if removed > 0 then
        notes = kept
        log('«Â¿Ì ' .. removed .. ' Ãı≥¨π˝ 5 ÃÏµƒº«¬º')
    end
    return removed
end

local function normalize()
    for a = 2, #notes do
        local k = notes[a]
        local b = a - 1
        while b >= 1 and (notes[b].date or '') > (k.date or '') do
            notes[b + 1] = notes[b]
            b = b - 1
        end
        notes[b + 1] = k
    end
end
local function diskRowCount()
    local cur = readAll()
    if not cur then return 0 end
    local n = 0
    for line in cur:gmatch('[^\r\n]+') do
        if line:sub(1, 1) ~= '#' and line ~= '' then n = n + 1 end
    end
    return n
end

function writeAll(allowShrink)
    -- ±£œ’∂˛£∫ƒ⁄¥ÊÃı ˝±»¥≈≈Ã…Ÿ 3 Ãı“‘…œ ±æ‹æ¯–¥≈Ã£®∑¿÷πΩ‚Œˆ“Ï≥£µº÷¬≈˙¡ø∂™ ß£©
    -- allowShrink£∫÷˜∂Ø«Â¿Ì£®clearAllSkips …ææ…◊‘∂Ø±„«©£© ±∑≈ø™’‚¥Œºı…ŸºÏ≤È
    local disk = diskRowCount()
    if disk > 0 and #notes < disk - 2 and not allowShrink then
        log('æ‹–¥£∫ƒ⁄¥Ê ' .. #notes .. ' Ãı < ¥≈≈Ã ' .. disk .. ' Ãı')
        return false
    end
    -- ±£œ’£∫ƒ⁄¥Ê¿Ô“ªÃı∂º√ª”–°¢µ´¥≈≈Ã…œªπ”–ƒ⁄»› ±£¨æ‹æ¯–¥≈Ã£®‘¯∞—”√ªß±„«©«Â¡„£©
    if #notes == 0 then
        local cur0 = readAll()
        if cur0 then
            local had = 0
            for line in cur0:gmatch('[^\r\n]+') do
                if line:sub(1, 1) ~= '#' and line ~= '' then had = had + 1 end
            end
            if had > 0 then
                log('æ‹–¥£∫ƒ⁄¥ÊŒ™ø’µ´¥≈≈Ã”– ' .. had .. ' Ãı')
                return false
            end
        end
    end
    prune()
    count = #notes
    local cur = readAll()
    if cur and #cur > 0 then
        -- BAK ‘⁄ boot() ¿Ô≤≈∏≥÷µ£ª∆Ù∂Ø‘Á∆⁄æÕ–¥≈Ã ±“™◊‘º∫∂µµ◊
        local bak = BAK or (SKIN:GetVariable('CURRENTPATH') .. 'notes.txt.bak')
        local bf = io.open(bak, 'wb')
        if not bf and BAK_ALT then bf = io.open(BAK_ALT, 'wb') end
        if bf then bf:write(cur); bf:close() end
    end
    return writeRaw(serialize())
end

local function parse(data)
    local list = {}
    local version = 'v3'
    local gcols, grows, gscale, gtheme, gpage = nil, nil, nil, nil, nil
    for line in (data .. '\n'):gmatch('([^\r\n]*)\r?\n') do
        local l = line
        if l:sub(1, 1) == '#' then
            if l:find('FatFishNote') then
                if l:find('v1') then version = 'v1'
                elseif l:find('v2') then version = 'v2'
                else version = 'v3' end
            end
            local c, r = l:match('#grid cols=(%d+) rows=(%d+)')
            if c then gcols, grows = tonumber(c), tonumber(r) end
            local sc = l:match('#grid .*scale=([%d%.]+)')
            if sc then gscale = tonumber(sc) end
            local th = l:match('#theme%s+(%d+)')
            if th then gtheme = tonumber(th) end
            local pg = l:match('#page%s+(%d+)')
            local sk, skn = l:match('#autoskip%s+(%d%d%d%d%-%d%d%-%d%d)%s*(.*)$')
            if sk then
                skn = tostring(skn or ''):gsub('%s+$', '')
                if skn ~= '' then autoskips[sk .. '|' .. skn] = true else autoskips[sk] = true end
            end
            if pg then gpage = tonumber(pg) end
        elseif l ~= '' then
            if #list < MAXN then
                local f = {}
                for part in (l .. '\t'):gmatch('([^\t]*)\t') do f[#f + 1] = part end
                local d = f[1]
                if d and d:match('^%d%d%d%d%-%d%d%-%d%d$') and f[2] then
                    local s, th, pn, im, lk = f[4], f[5], f[6], f[7], f[8]
                    list[#list + 1] = { date = d, name = f[2], text = f[3] or '',
                        src = (s == 'ai' and 'ai') or (s == 'auto' and 'auto') or 'user',
                        theme = tonumber(th) or 1,
                        pin = (pn == '1') or nil,
                        img = (im and im:match('^[%w_%-]+$') and not im:match('^%d%d%d%d%-%d%d%-%d%d$') and im) or nil,
                        locked = (lk == '1') or nil }
                else
                    local name, txt = l:match('^([^\t]*)\t(.*)$')
                    if version == 'v1' or not name then name, txt = nil, l end
                    list[#list + 1] = { date = todayStr(), name = name, text = txt, src = 'user' }
                end
            end
        end
    end
    return list, gcols, grows, gscale, gtheme, gpage
end

-- Ω⁄∆¯£®2026/2027£¨∞¥–Ë«Û∏¯∂®±Ì£¨≤ªÕ∆À„£©
local cnCache = {}

local function monthKeyOf(date) return date:sub(1, 7) end

local function currentMonthKey()
    return string.format('%04d-%02d', tonumber(SKIN:GetVariable('Y')) or 2026, tonumber(SKIN:GetVariable('M')) or 10)
end


local TRAD = { '¥∫Ω⁄', '‘™œ¸', '∂ÀŒÁ', '÷–«Ô', '÷ÿ—Ù', '∫Æ“¬', '¿∞∞À', '≥˝œ¶', '∆ﬂœ¶', '÷–‘™', '¡˙ÃßÕ∑', '–°ƒÍ', '«Â√˜' }
local TERMS = { '¡¢¥∫','”ÍÀÆ','æ™’›','¥∫∑÷','π»”Í','¡¢œƒ','–°¬˙','√¢÷÷','œƒ÷¡','–° Ó','¥Û Ó','¡¢«Ô','¥¶ Ó','∞◊¬∂','«Ô∑÷','∫Æ¬∂','À™Ωµ','¡¢∂¨','–°—©','¥Û—©','∂¨÷¡','–°∫Æ','¥Û∫Æ' }

local function isDotDay(t)
    if not t or t == '' then return false end
    for _, k in ipairs(TERMS) do if t:find(k, 1, true) then return true end end
    for _, k in ipairs(TRAD) do if t:find(k, 1, true) then return true end end
    return false
end


local function isFestivalText(t)
    if not t or t == '' then return false end
    local n = #t
    if n == 4 then
        local b = t:sub(1, 2)
        if b == string.char(179, 245) then return false end
        if b == string.char(202, 174) then return false end
        if b == string.char(216, 165) then return false end
        if t == string.char(200, 253, 202, 174) then return false end
    elseif n == 6 then
        if t:sub(1, 2) == string.char(182, 254) and t:sub(3, 4) == string.char(202, 174) then return false end
    end
    return true
end

local function cnFor(monthKey, day)
    local cache = cnCache[monthKey]
    if not cache then
        if monthKey ~= currentMonthKey() then return '' end
        cache = {}
        for d = 1, 31 do
            local m = SKIN:GetMeasure('CN' .. d)
            cache[d] = m and m:GetStringValue() or ''
        end
        cnCache[monthKey] = cache
    end
    local v = cache[day] or ''
    return isFestivalText(v) and v or ''
end

local function holidayOf(date)
    local d = tonumber(date:sub(9, 10))
    if not d then return '' end
    return cnFor(monthKeyOf(date), d)
end

function noteSoftBreak(s)
    -- ÷ª∏¯¥ø ASCII µƒ≥¨≥§Œﬁø’∏Ò¥Æº”∂œµ„£®GBK Œƒ±æ≤ªƒ‹≤Â UTF-8 ◊÷∑˚£©
    if not s or #s < 18 then return s end
    local parts = {}
    for tok in tostring(s):gmatch('[^\32\9]+') do
        if #tok > 18 and tok:match('^[%z\1-\127]+$') then
            local out, n = {}, 0
            for ch in tok:gmatch('.') do
                out[#out + 1] = ch
                n = n + 1
                if n % 12 == 0 then out[#out + 1] = ' ' end
            end
            parts[#parts + 1] = table.concat(out)
        else
            parts[#parts + 1] = tok
        end
    end
    return table.concat(parts, ' ')
end

-- Ω«±ÍÀÿ≤ƒ£®À≥–Úº¥”“º¸°∏ªª≤ÂÕº°πµƒ—≠ª∑À≥–Ú£©
IMG_LIST = { 'happy', 'note', 'cat', 'rice', 'snack', 'dance',
             'dove', 'flute', 'gift', 'leaves', 'pumpkin', 'snowman' }
IMG_DIR = nil


function metrics()
    local s = scale
    return rnd(B_MARGIN * s), rnd(B_CARD_W * s), rnd(B_GAP_X * s),
        rnd(144 * s), rnd(B_GAP_Y * s), rnd(B_BOTTOM * s), rnd(B_CARD_H * s)
end
local function fixedW()
    local _, cardW, gapX = metrics()
    return cardW + gapX
end

function baseW(c) return B_MARGIN * 2 + (B_CARD_W + B_GAP_X) + c * B_CARD_W + (c - 1) * B_GAP_X end
function baseH(r) return B_HEADER + 24 + r * B_CARD_H + (r - 1) * B_GAP_Y + B_BOTTOM end
local function maxScaleFor(r)
    local sw, sh = num('screenW'), num('screenH')
    if sw <= 0 then sw = 2560 end
    if sh <= 0 then sh = 1440 end
    local m = SCALE_MAX
    if baseW(cols) > 0 then m = math.min(m, sw / baseW(cols)) end
    if baseH(r) > 0 then m = math.min(m, sh / baseH(r)) end
    if m < SCALE_MIN then m = SCALE_MIN end
    return m
end
local function computePitch(r, ch, header, bottom, gapY)
    local scr = num('screenH'); if scr <= 0 then scr = 1440 end
    local fit = math.floor((scr - header - bottom - gapY * (r - 1)) / r)
    local p = math.min(rnd(132 * scale), fit)
    local minP = rnd(96 * scale)
    if p < minP then p = minP end
    if header + r * p - gapY + bottom > scr then p = math.max(fit, 72) end
    return p
end


local function fixedRect()
    local margin, cardW, gapX, header, gapY = metrics()
    local fw = fixedW() - gapX
    local fh = rows * cardH + (rows - 1) * gapY
    return margin, header, fw, fh
end

local function fixedHit(x, y)
    local fx, fy, fw, fh = fixedRect()
    return x >= fx and x <= fx + fw and y >= fy and y <= fy + fh
end


local function fixedCount()
    local n = 0
    for i = 1, #notes do
        local x = notes[i]
        if x and x.pin then n = n + 1 end
    end
    return n
end

-- ≥£◊§«¯£∫∞¥ y ’“◊ÓøøΩ¸µƒ≤Â»ÎŒª£®1..N+1£©£¨≤¢ªªÀ„≥… notes  ˝◊Èœ¬±Í
layout = nil
BOOTED = false
local FAVP = { t = -1 }

local FIXUI = { scroll = 0, hovering = false, lastAct = 0, sawLeave = false, half = '', t = 0, upY = 0, dnY = 0, upBase = 0, dnBase = 0 }

local function fixedMaxScroll()
    return math.max(0, fixedCount() - math.max(1, rows))
end

local function fixedPaint()
    if favIsOpen() then
        hide('FixedBar'); hide('FixedBarThumb'); hide('FixedBarUp'); hide('FixedBarDown'); hide('FixedHover')
        return
    end
    local n = fixedCount()
    local maxS = fixedMaxScroll()
    if maxS <= 0 then
        hide('FixedBar'); hide('FixedBarThumb'); hide('FixedBarUp'); hide('FixedBarDown')
        return
    end
    local margin, cardW, gapX, header, gapY = metrics()
    local fw = fixedW() - gapX
    local fh = rows * cardH + (rows - 1) * gapY
    local bw = math.max(2, rnd(3 * scale))
    -- ∑≈‘⁄ø®∆¨”Î∑÷∏Ùœﬂ÷Æº‰µƒø’œ∂¿Ô£¨±—π‘⁄ø®∆¨…œ
    local bx = margin + cardW + rnd((gapX - bw) / 2)
    setOpt('FixedBar', 'X', bx); setOpt('FixedBar', 'Y', header)
    setOpt('FixedBar', 'Shape', 'Rectangle 0,0,' .. bw .. ',' .. fh .. ',' .. rnd(2 * scale) .. ' | Fill Color 255,255,255,28 | StrokeWidth 0')
    show('FixedBar')
    local thumbH = math.max(rnd(24 * scale), rnd(fh * rows / n))
    local span = fh - thumbH
    local ty = header + (maxS > 0 and rnd(span * FIXUI.scroll / maxS) or 0)
    setOpt('FixedBarThumb', 'X', bx); setOpt('FixedBarThumb', 'Y', ty)
    setOpt('FixedBarThumb', 'Shape', 'Rectangle 0,0,' .. bw .. ',' .. thumbH .. ',' .. rnd(2 * scale) .. ' | Fill Color ' .. C.accent .. ',190 | StrokeWidth 0')
    show('FixedBarThumb')
    FIXUI.thumbY, FIXUI.thumbH = ty, thumbH
    FIXUI.trackY, FIXUI.trackH = header, fh
    -- “Á≥ˆÃ· æ£∫ªπƒ‹Õ˘…œ/Õ˘œ¬πˆ ±£¨πÏµ¿¡Ω∂Àœ‘ æ–°»˝Ω«
    local aw = math.max(4, rnd(5 * scale))
    local upY = header + rnd(1 * scale)
    local dnY = header + fh - aw - rnd(1 * scale)
    setOpt('FixedBarUp', 'X', bx + bw / 2); setOpt('FixedBarUp', 'Y', upY + aw / 2)
    setOpt('FixedBarUp', 'FontSize', math.max(6, rnd(7 * scale)))
    setOpt('FixedBarDown', 'X', bx + bw / 2); setOpt('FixedBarDown', 'Y', dnY + aw / 2)
    setOpt('FixedBarDown', 'FontSize', math.max(6, rnd(7 * scale)))
    FIXUI.upBase, FIXUI.dnBase = upY + aw / 2, dnY + aw / 2   -- ”Î setOpt  ±±£≥÷“ª÷¬
    if FIXUI.scroll > 0 then show('FixedBarUp') else hide('FixedBarUp') end
    if FIXUI.scroll < maxS then show('FixedBarDown') else hide('FixedBarDown') end
end

function fixedScroll(delta)
    if favIsOpen() then return end
    -- Ωªª•º¥»°œ˚¥˝“˛≤ÿ£®œ‡µ±”⁄¥Ú∂œ°∏≥ÈÃÎªÿµØ°π£©
    FIXUI.hovering = true
    FIXUI.lastAct = os.clock()
    FIXUI.sawLeave = false
    delta = tonumber(delta) or 0
    FIXUI.scroll = clamp(FIXUI.scroll + delta, 0, fixedMaxScroll())
    layout()
end

function fixedBarClick(mx, my)
    if favIsOpen() then return end
    FIXUI.hovering = true
    FIXUI.lastAct = os.clock()
    FIXUI.sawLeave = false
    -- meter ∂Ø◊˜¿Ôµƒ $MouseX$/$MouseY$  «œ‡∂‘∏√ meter µƒ£¨œ»ªªÀ„≥…∆§∑Ù◊¯±Í
    local hm = SKIN:GetMeter('FixedHover')
    mx = (tonumber(mx) or 0) + ((hm and hm:GetX()) or 0)
    my = (tonumber(my) or 0) + ((hm and hm:GetY()) or 0)
    local maxS = fixedMaxScroll()
    if maxS <= 0 then return end
    local step = math.max(1, rows)   -- “ª“≥ = µ±«∞◊Ó∏ﬂ¡–ƒ‹∑≈œ¬µƒ’≈ ˝
    local ty = FIXUI.trackY or 0
    local th = FIXUI.trackH or 0
    local mid = ty + th / 2
    if my < mid then
        FIXUI.scroll = clamp(FIXUI.scroll - step, 0, maxS)
    else
        FIXUI.scroll = clamp(FIXUI.scroll + step, 0, maxS)
    end
    layout()
end

function fixedClick(my)
    if cardClicksLocked() then return end
    if favIsOpen() then return end
    my = tonumber(my) or 0
    local maxS = fixedMaxScroll()
    if maxS <= 0 then return end
    local hm = SKIN:GetMeter('FixedHover')
    local h = (hm and hm:GetH()) or 0
    local step = math.max(1, rows)
    local delta = (my < h / 2) and -step or step
    FIXUI.scroll = clamp(FIXUI.scroll + delta, 0, maxS)
    FIXUI.hovering = true
    FIXUI.lastAct = os.clock()
    FIXUI.sawLeave = false
    layout()
end

function fixedPage(dir)
    if favIsOpen() then return end
    local maxS = fixedMaxScroll()
    if maxS <= 0 then return end
    local step = math.max(1, rows)
    FIXUI.scroll = clamp(FIXUI.scroll + ((dir == 'down') and step or -step), 0, maxS)
    FIXUI.hovering = true
    FIXUI.lastAct = os.clock()
    FIXUI.sawLeave = false
    layout()
end

function fixedHalf(h)
    if favIsOpen() then return end
    FIXUI.half = h or ''
    FIXUI.t = 0
    fixedEnter()
end

function fixedHalfLeave()
    FIXUI.half = ''
    FIXUI.t = 0
    fixedLeave()
end

function fixedEnter()
    if favIsOpen() then return end
    FIXUI.hovering = true
    FIXUI.lastAct = os.clock()
    FIXUI.sawLeave = false
    fixedPaint()
    SKIN:Bang('!Redraw')
end

function fixedLeave()
    FIXUI.hovering = false
    FIXUI.sawLeave = true
    FIXUI.leaveAt = os.clock()
    fixedPaint()
    SKIN:Bang('!Redraw')
end

-- ∑µªÿ°∏ ˝◊ÈŒª°π£®µ⁄º∏∏ˆ pin ±„«©£¨1..N+1£©£¨“—æ≠À„…œπˆ∂Ø∆´“∆°£
-- ‘§¿¿øÚ“™◊‘º∫ªªÀ„≥…∆¡ƒª––£∫Y = header + (slot - FIXUI.scroll - 1) * pitch
local function fixedSlotAt(y)
    local _, _, _, header = metrics()
    local n = fixedCount()
    -- ∆¡ƒª––£∫œﬁ∂®‘⁄ø… ”«¯ƒ⁄£®rows+1  «◊Ó∫Û“ª––÷Æ∫Ûƒ«“ª∏Ò£©
    local maxScreen = math.min(rows or 1, math.max(n, 1)) + 1
    -- ”√ floor ∂¯≤ª « round£∫slotPos ∑µªÿµƒ «ø®∆¨◊Û…œΩ«£¨¬‰µ„“™À„°∏ Û±Í¬‰‘⁄ƒƒ“ª––°π£¨
    -- ÷Æ«∞ +0.5  «∞¥––±ﬂΩÁÀƒ…·ŒÂ»Î£¨ª·»√ Û±Í‘⁄∏√––œ¬∞Î≤ø ±±ª≈–µΩœ¬“ª––°£
    local screenR = math.floor(((y or 0) - header) / pitch) + 1
    if screenR < 1 then screenR = 1 end
    if screenR > maxScreen then screenR = maxScreen end
    --  ˝◊ÈŒª = ∆¡ƒª–– + πˆ∂Ø∆´“∆
    local arrR = screenR + (FIXUI and FIXUI.scroll or 0)
    if arrR > n + 1 then arrR = n + 1 end
    if arrR < 1 then arrR = 1 end
    return arrR
end

local function pinnedInsertIndex(k)
    local seen = 0
    for i = 1, #notes do
        local x = notes[i]
        if x and x.pin then
            seen = seen + 1
            if seen == k then return i end
        end
    end
    return count + 1
end

local function insertPinnedAt(k, note)
    note.pin = true
    local idx = pinnedInsertIndex(k)
    table.insert(notes, idx, note)
    count = #notes
end


-- ◊‘”˙£∫∞— notes ¿Ôµƒ nil ø’∂¥—πµÙ£¨±£≥÷ count ”Î #notes “ª÷¬
function compactNotes()
    local out = {}
    for i = 1, #notes do
        if notes[i] then out[#out + 1] = notes[i] end
    end
    if #out ~= #notes then
        notes = out
        -- SKIN:Bang('!Log', 'COMPACT ' .. #out, 'Notice')
    end
    count = #notes
end

local function buildColumns()
    local dragging = (dragIdx and dragIdx >= 1) or NEW_DRAG or (FAVUI and (FAVUI.drag or FAVUI.dropping or FAVUI.favCopy)) or (COPY and COPY.idx)
    if not dragging then
        -- ÷ª≤√Œ≤≤øø’––¡–£ª÷–º‰ø’¡–¥˙±Ì°∏∏√»’Œﬁ±„«©°π£¨±ÿ–Î±£¡Ù£¨∑Ò‘Ú»’∆⁄¥ÌŒª
        local lastCol = 0
        for i = 1, count do
            if not notes[i].pin then
                local dc = dateDiff(baseDate, notes[i].date or baseDate)
                if dc + 1 > lastCol then lastCol = dc + 1 end
            end
        end
        cols = lastCol
        if cols < 2 then cols = 2 end
        if cols > MAX_COLS then cols = MAX_COLS end
    end
    colLists = {}
    for c = 1, cols do colLists[c] = {} end
    compactNotes()
    for i = 1, count do
        local n = notes[i]
        if n and not n.pin then
            local dc = dateDiff(baseDate, n.date or baseDate)
            if dc >= 0 and dc < cols then table.insert(colLists[dc + 1], i) end
        end
    end
    local mx = 1
    for c = 1, cols do if #colLists[c] > mx then mx = #colLists[c] end end
    rows = math.max(1, mx)
    if dragging and gridRows > rows then rows = gridRows end
    -- gridRows is only the temporary drag-time row floor.
    -- Once no drag is active, sync it back to the real row count so the next
    -- drag to a new date column does not inherit an old expanded height.
    if not dragging then gridRows = rows end
end

local function slotPos(r, c)
    local margin, cardW, gapX, header = metrics()
    return margin + fixedW() + (c - 1) * (cardW + gapX), header + (r - 1) * pitch
end

local function colDate(c) return dateAdd(baseDate, c - 1) end


-- –¬Ω®±„«©µƒ∫œ∑®¬‰µ„£∫±ÿ–Î‘⁄¡–Õ∑œ¬—ÿ“‘œ¬°¢ø¥∞Âµ◊±ﬂ“‘…œ
local function boardYOk(y)
    local _, _, _, header = metrics()
    local h = tonumber(SKIN:GetVariable('SH')) or 0
    return y >= header - rnd(2 * scale) and (h <= 0 or y <= h - rnd(2 * scale))
end

local function targetCell(x, y)
    local margin, cardW, gapX, header, gapY, bottom, ch = metrics()
    local c = math.floor((x - margin - fixedW()) / (cardW + gapX)) + 1
    local r = math.floor((y - header) / pitch) + 1
    if c < 1 then c = 1 end
    if r < 1 then r = 1 end
    if c > cols then
        if c <= MAX_COLS and baseW(c) * scale <= num('screenW') then
            cols = c
            buildColumns()
            pitch = computePitch(rows, ch, header, bottom, gapY)
            cardH = pitch - gapY
            return -1, -1, true
        end
        return -1, -1, false
    end
    if r > rows then
        if baseH(r) * scale <= num('screenH') then
            gridRows = r; buildColumns()
            pitch = computePitch(rows, ch, header, bottom, gapY)
            cardH = pitch - gapY
            return -1, -1, true
        end
        return -1, -1, false
    end
    return c, r, true
end

local hintFixed = false
local hintFixedSlot = 1
local newFixed = false
local newFixedSlot = 1

local hoverIdx = -1
local cardNote = {}

local function refreshDel()
    for k = 0, MAXN - 1 do
        if hoverIdx == k and k < (count or 0) then
            show('Del' .. k); show('DelBox' .. k)
        else
            hide('Del' .. k); hide('DelBox' .. k)
        end
    end
end

local cardXY

function ring()
    local target = (dragIdx and dragIdx >= 1) and dragIdx or (hoverIdx >= 0 and hoverIdx + 1 or -1)
    if target and target >= 1 and target <= count and dragIdx < 1 then
        local x, y = cardXY(target)
        -- À„≤ª≥ˆŒª÷√æÕ∂™µΩ¥∞ø⁄Õ‚£¨±‘⁄ ±º‰¡–µ⁄“ª∏Ò…¡“ªœ¬
        if not x then x, y = -500, -500 end
        local _, cw2, _, _, gapY2, _, _ = metrics()
        local ch2 = pitch - gapY2
        -- π‚»¶∏˙ÀÊ∏√±„«©◊‘º∫µƒ≈‰…´
        local nth = (notes[target] and tonumber(notes[target].theme)) or 1
        local th = THEMES[clamp(nth, 1, 4)]
        local inset = rnd(2 * scale)
        hide('SelRing')
        setOpt('SelRing', 'X', x - inset); setOpt('SelRing', 'Y', y - inset)
        setOpt('SelRing', 'Shape', 'Rectangle 0,0,' .. (cw2 + inset * 2) .. ',' .. (ch2 + inset * 2) .. ',' .. rnd(13 * scale) .. ' | Fill Color 0,0,0,0 | StrokeWidth ' .. math.max(1, rnd(2 * scale)) .. ' | Stroke Color ' .. th.accent .. ',255')
        SKIN:Bang('!UpdateMeter', 'SelRing')
        show('SelRing')
    else
        hide('SelRing')
    end
end

local function hideCard(i)
    local m = i - 1
    setOpt('CardClip' .. m, 'Shape', 'Rectangle -100,-100,1,1,0 | Fill Color 255,255,255,255 | StrokeWidth 0')
    local wasShown = cardNote[m] ~= nil
    for _, p in ipairs({ 'Card', 'Head', 'Name', 'Del', 'Text', 'Img', 'CardGlowMask', 'CardGlow', 'CardBarHit', 'CardImgClip', 'DelBox', 'CardBar', 'CardBarClip' }) do hide(p .. m) end
    if wasShown then
        -- Hidden zero-size meters still extend DynamicWindowSize from their old X/Y.
        -- Park all root-level card meters; updateCard() resets their X/Y when shown again.
        for _, p in ipairs({ 'Card', 'Head', 'Name', 'Del', 'Text', 'Img', 'CardGlowMask', 'CardBarHit', 'CardImgClip', 'DelBox', 'CardBarClip', 'CardClip' }) do
            setOpt(p .. m, 'X', -500); setOpt(p .. m, 'Y', -500)
            SKIN:Bang('!UpdateMeter', p .. m)
        end
    end
    cardNote[m] = nil
end

local function themeColors() return THEMES[clamp(theme, 1, 4)] end



local function cardShape(m, isAI, th)
    local margin, cardW, gapX, header, gapY, bottom, ch = metrics()
    th = th or themeColors()
    local rr = rnd(12 * scale)
    local fill, stroke = th.card, th.stroke
    local accentCol = isAI and C.accentBlue or th.accent
    if isAI then fill, stroke = '26,58,74,225', '' .. C.accentBlue .. ',95' end
    local barH = math.max(6, rnd(9 * scale))
    local barR = math.max(1, rnd(4.5 * scale))
    local barX = rnd(40 * scale)
    local barY = -rnd(4 * scale)
    local barW = math.max(20, cardW - rnd(80 * scale))
    setOpt('Card' .. m, 'Shape', 'Rectangle 0,0,' .. cardW .. ',' .. cardH .. ',' .. rr .. ' | Fill Color ' .. fill .. ' | StrokeWidth ' .. math.max(1, rnd(1 * scale)) .. ' | Stroke Color ' .. stroke)
    setOpt('Card' .. m, 'Shape2', 'Rectangle 0,0,1,1,0 | Fill Color 0,0,0,0 | StrokeWidth 0')
    -- accent bar: own meter + clipped by the card's rounded outline so the thicker bar stays inside the top edge
    setOpt('CardBarClip' .. m, 'Shape', 'Rectangle 0,0,' .. cardW .. ',' .. cardH .. ',' .. rr .. ' | Fill Color 255,255,255,255 | StrokeWidth 0')
    setOpt('CardBar' .. m, 'Shape', 'Rectangle ' .. barX .. ',' .. barY .. ',' .. barW .. ',' .. barH .. ',' .. barR .. ' | Fill Color ' .. accentCol .. ',255 | StrokeWidth 0')
    -- invisible hit strip: above the accent bar, below text; clicking it cycles this card's theme
    local hitH = rnd(14 * scale)
    setOpt('CardBarHit' .. m, 'Shape', 'Rectangle ' .. math.max(0, barX - rnd(8 * scale)) .. ',0,' .. (barW + rnd(16 * scale)) .. ',' .. hitH .. ',' .. rnd(7 * scale) .. ' | Fill Color 0,0,0,1 | StrokeWidth 0')
    -- A2 top glow: enlarged rounded bar + vertical gradient (GV) + horizontal alpha mask (GH via Container)
    local gw = cardW - rnd(60 * scale)
    local gh = rnd(36 * scale)
    local gr = rnd(18 * scale)
    local fade = 14.5 / (gw / scale)
    if fade > 0.20 then fade = 0.20 end
    local gv = '270 | ' .. accentCol .. ',0 ; 0.0 | ' .. accentCol .. ',8 ; 0.07 | ' .. accentCol .. ',18 ; 0.15 | ' .. accentCol .. ',34 ; 0.23 | ' .. accentCol .. ',54 ; 0.29 | ' .. accentCol .. ',68 ; 0.33 | ' .. accentCol .. ',84 ; 0.38 | ' .. accentCol .. ',95 ; 0.415 | ' .. accentCol .. ',64 ; 0.445 | ' .. accentCol .. ',48 ; 0.50 | ' .. accentCol .. ',30 ; 0.58 | ' .. accentCol .. ',17 ; 0.667 | ' .. accentCol .. ',8 ; 0.78 | ' .. accentCol .. ',3 ; 0.89 | ' .. accentCol .. ',0 ; 1.0'
    local ghstr = '180 | 0,0,0,0 ; 0.0 | 0,0,0,255 ; ' .. string.format('%.4f', fade) .. ' | 0,0,0,255 ; ' .. string.format('%.4f', 1 - fade) .. ' | 0,0,0,0 ; 1.0'
    setOpt('CardGlowMask' .. m, 'GH', ghstr)
    setOpt('CardGlowMask' .. m, 'Shape', 'Rectangle 0,0,' .. gw .. ',' .. gh .. ',' .. gr .. ' | Fill LinearGradient GH | StrokeWidth 0')
    setOpt('CardGlow' .. m, 'GV', gv)
    setOpt('CardGlow' .. m, 'Shape', 'Rectangle 0,0,' .. gw .. ',' .. gh .. ',' .. gr .. ' | Fill LinearGradient GV | StrokeWidth 0')
    local hh = rnd(26 * scale)
    local dotR = math.max(2, rnd(2.8 * scale))
    setOpt('Head' .. m, 'Shape', 'Rectangle 0,0,' .. (cardW - 2) .. ',' .. hh .. ',' .. rnd(10 * scale) .. ' | Fill Color ' .. accentCol .. ',0 | StrokeWidth 0')
    setOpt('Head' .. m, 'Shape2', 'Ellipse ' .. rnd(19 * scale) .. ',' .. rnd(13.5 * scale) .. ',' .. dotR .. ' | Fill Color ' .. accentCol .. ',255 | StrokeWidth 0')
    setOpt('Name' .. m, 'FontSize', rnd(11 * scale))
    setOpt('Name' .. m, 'FontWeight', 600)
    setOpt('Name' .. m, 'FontColor', isAI and ('' .. C.accentBlue .. ',255') or ('' .. C.text .. ',252'))
    setOpt('Name' .. m, 'StringEffect', 'Border')
    setOpt('Name' .. m, 'FontEffectColor', '0,0,0,60')
    setOpt('Del' .. m, 'FontSize', rnd(12 * scale))
    setOpt('Del' .. m, 'FontColor', '' .. C.text .. ',200')
    setOpt('DelBox' .. m, 'Shape', 'Rectangle 0,0,' .. rnd(22 * scale) .. ',' .. rnd(22 * scale) .. ',' .. rnd(6 * scale) .. ' | Fill Color ' .. accentCol .. ',16 | StrokeWidth 1 | Stroke Color ' .. accentCol .. ',85')
    setOpt('Text' .. m, 'FontSize', rnd(10 * scale))
    setOpt('Text' .. m, 'FontWeight', 600)
    setOpt('Text' .. m, 'FontColor', th.head)
    setOpt('Text' .. m, 'W', math.max(20, cardW - rnd(28 * scale)))
    -- ∏ﬂ∂»∏¯◊„£¨”…Õ≥“ªµƒ CardClip ◊©«Ω√…∞Ê≤√ºÙ£®»›∆˜±æ…Ì≤ªªÊ÷∆£¨À˘“‘≤ªƒ‹ƒ√ Card µ±√…∞Ê£©
    setOpt('Text' .. m, 'H', 4000)
    setOpt('Text' .. m, 'ClipString', '2')
    setOpt('Text' .. m, 'Container', 'CardClip' .. m)
end


-- ÷ª”–“ªÃ◊≈‰…´µ„£∫–¸Õ£ƒƒ’≈æÕ“∆µΩƒƒ’≈
local SWATCH_COLORS = { '94,196,168', '179,150,245', '116,166,248', '242,185,110' }

local function placeSwatches(m)
    -- …´µ„“—“∆≥˝£®µ„ª˜≤ªø…øø£©£ª≈‰…´∏ƒ”…±ÍÃ‚Ãıµ•ª˜—≠ª∑
    return false
end

-- …´∞Â√◊Ãÿ£®Sw_1..4£©“—æ≠≤ª¥Ê‘⁄¡À£¨≤ÿ/œ‘÷Æ«∞œ»»∑»œ£¨±‹√‚»’÷æÀ¢ !HideMeter not found
function swMetersExist()
    return SKIN:GetMeter('Sw_1') ~= nil
end

function hoverCard(m)
    if cardClicksLocked() then return end
    if boardLocked() then return end
    if favIsOpen() then return end
    -- ’˝‘⁄Õœƒ≥’≈±„«© ±£¨∆‰À¸ø®∆¨µƒ–¸∏°“ª¬…≤ªœÏ”¶£®∑Ò‘Úª·≤–¡Ù—°÷–øÚ/…´∞Â£¨ø®∆¨ªπª·…¡“ªœ¬£©
    if (dragIdx and dragIdx >= 1) or NEW_DRAG then return end
    m = tonumber(m) or -1
    hoverIdx = m
    refreshDel()
    ring()
    SKIN:Bang('!Redraw')
end

-- global: Note_Picker.lua resetScrollFor() calls this from its own chunk
autoReset = nil

function leaveCard(mx, my)
    if cardClicksLocked() then return end
    autoReset()
    if boardLocked() then return end
    if (dragIdx and dragIdx >= 1) or NEW_DRAG then return end
    -- Immediate hide: the old SwTimer delayed-hide path was dead code and has been removed.
    SWOWN = -1
    hoverIdx = -1
    refreshDel()
    ring()
    SKIN:Bang('!Redraw')
end


function swatchClick(k)
    -- favOpen  «∫Û…˘√˜µƒ local£¨’‚¿Ôµƒ◊‘”…±‰¡øª·Ω‚Œˆ≥…»´æ÷£¨±ÿ–Î◊ﬂ∫Ø ˝≤È—Ø
    if favIsOpen() then
        setFavTheme(k)
    else
        local owner = (hoverIdx >= 0) and hoverIdx or SWOWN
        if owner and owner >= 0 then setCardTheme(owner, k) end
    end
end

function cycleTheme(i)
    if cardClicksLocked() then return end
    i = tonumber(i)
    if not i or not notes[i] then return end
    local cur = clamp(tonumber(notes[i].theme) or 1, 1, 4)
    notes[i].theme = (cur % 4) + 1
    resetScrollFor(i)
    if notes[i].src == 'auto' then notes[i].locked = true end
    writeAll()
    SKIN:Bang('!CommandMeasure', 'NoteLua', 'relayoutWeather()')
    placeSwatches(i - 1)
end

function setCardTheme(m, k)
    local i = cardNote[tonumber(m)]
    if not i or not notes[i] then return end
    notes[i].theme = clamp(tonumber(k) or 1, 1, 4)
    writeAll()
    SKIN:Bang('!CommandMeasure', 'NoteLua', 'relayoutWeather()')
    placeSwatches(m)
end

-- ===== ø®∆¨’˝Œƒπˆ∂Ø£®∞¥––«–∑÷£¨≤ª∂Ø√◊Ãÿ∏ﬂ∂»£©=====
SCROLL = SCROLL or {}
local LINE_CACHE = {}

-- ¥÷¬‘π¿À„◊÷∑˚øÌ∂»£∫÷–Œƒ∞¥ 1 ∏ˆ◊÷∫≈£¨Œ˜Œƒ∞¥ 0.55 ∏ˆ◊÷∫≈
local function charW(ch, fs)
    local b = string.byte(ch) or 0
    if b >= 128 then return fs end
    return fs * 0.55
end

-- ∞¥øÌ∂»∞—’˝Œƒ≤≥…ø… ”––£®Rainmeter µƒ Lua  « 5.1£¨√ª”– utf8 ø‚£ª◊÷∑˚¥Æ « GBK ◊÷Ω⁄£©
local function wrapLines(text, w, fs)
    local key = (text or '') .. '|' .. w .. '|' .. fs
    local cached = LINE_CACHE[key]
    if cached then return cached end
    local lines, cur, curW = {}, '', 0
    local i, n = 1, #text
    while i <= n do
        local b = text:byte(i)
        local ch, cw
        if b == 10 then
            lines[#lines + 1] = cur
            cur, curW = '', 0
            i = i + 1
        else
            if b == 13 then
                i = i + 1
            elseif b >= 128 and i + 1 <= n then
                ch = text:sub(i, i + 1); i = i + 2; cw = fs
            else
                ch = text:sub(i, i); i = i + 1; cw = fs * 0.55
            end
            if ch then
                if curW + cw > w and cur ~= '' then
                    lines[#lines + 1] = cur
                    cur, curW = ch, cw
                else
                    cur = cur .. ch
                    curW = curW + cw
                end
            end
        end
    end
    if cur ~= '' then lines[#lines + 1] = cur end
    if #lines == 0 then lines[1] = '' end
    LINE_CACHE[key] = lines
    return lines
end

local function bodyClipTop() return rnd(36 * scale) end
local function bodyClipBottomMargin() return rnd(16 * scale) end
local function textMetrics()
    local _, cardW = metrics()
    local fs = rnd(10 * scale)
    local w = math.max(20, cardW - rnd(28 * scale))
    local _, _, _, _, gapY = metrics()
    local viewH = math.max(20, cardH - bodyClipTop() - bodyClipBottomMargin())
    local lineH = math.max(1, rnd(fs * 1.35))
    return w, fs, viewH, lineH
end


-- ===== ’˝ŒƒŒﬁ∑Ï◊‘∂Øπˆ∂Ø£®–¸Õ£¥•∑¢£¨œÚ…œ—≠ª∑£©=====
AUTO = { m = -1, off = 0, segH = 0, seg = false, last = 0 }

local function probeTextH(note, w)
    setOpt('ScrollProbe', 'W', w)
    setOpt('ScrollProbe', 'Text', note.text)
    SKIN:Bang('!UpdateMeter', 'ScrollProbe')
    local pm = SKIN:GetMeter('ScrollProbe')
    return pm and pm:GetH() or 0
end

autoReset = function()
    if AUTO.m >= 0 and AUTO.seg then
        local m = AUTO.m
        local i = cardNote[m]
        if i and notes[i] then
            local d2 = notes[i].text
            if notes[i].name == 'ΩÒ»’∑¨æÁ' then d2 = d2:gsub(' £¸ ', '#CRLF#') end
            d2 = noteSoftBreak(d2)
            setOpt('Text' .. m, 'Text', d2)
            -- πÿº¸£∫πˆ∂Ø∏ƒπ˝ Y£¨∏¥Œª ±±ÿ–Î“ª∆ªπ‘≠£¨∑Ò‘ÚŒƒ◊÷Õ£‘⁄∞ÎΩÿ
            setOpt('Text' .. m, 'Y', rnd(40 * scale) - bodyClipTop())
            SKIN:Bang('!UpdateMeter', 'Text' .. m)
            SKIN:Bang('!Redraw')
        end
    end
    AUTO.m = -1; AUTO.off = 0; AUTO.segH = 0; AUTO.seg = false; AUTO.last = 0
end

function autoScrollTick()
    local calMoving = calAnim and calAnim.active
    if calHovering or calMoving then
        calSpin = (calSpin or 0) + (calMoving and 5.5 or 2.6)
    end
    if calMoving then
        local p = (os.clock() - calAnim.t0) / (calAnim.dur or 0.42)
        if p < 0 then p = 0 elseif p > 1 then p = 1 end
        local sn = math.sin(math.rad(90 * p))
        calMove = calAnim.from + (calAnim.to - calAnim.from) * sn
        local finished = false
        if p >= 1 then
            calMove = calAnim.to
            calAnim.active = false
            calExpanded = calAnim.to > 52
            finished = true
        end
        layoutCalendar()
        if finished then updateCalToggle() end
        updateCalSpin()
        SKIN:Bang('!Redraw')
    elseif calHovering then
        updateCalSpin()
        SKIN:Bang('!Redraw')
    end

    --  ’≤ÿ–«±Í¡∞‰Ù
    if FAVP.t >= 0 then
        FAVP.t = FAVP.t + 0.064
        if FAVP.t > 1.1 then
            for i = 1, 2 do SKIN:Bang('!HideMeter', 'FavPulse' .. i) end
            FAVP.t = -1
        else
            for i = 1, 2 do
                local q = (FAVP.t + (i - 1) * 0.55) % 1.1 / 1.1
                local rad = math.floor(6 + 26 * q)
                local fade = (1 - q)
                local m = 'FavPulse' .. i
                SKIN:Bang('!SetOption', m, 'Shape',  'Ellipse 48,48,' .. math.max(3, rad-6) .. ',' .. math.max(3, rad-6) .. ' | StrokeWidth ' .. math.max(1, math.floor(10*fade)) .. ' | Stroke Color 255,140,60,' .. math.floor(150*fade) .. ' | Fill Color 0,0,0,0')
                SKIN:Bang('!SetOption', m, 'Shape2', 'Ellipse 48,48,' .. rad .. ',' .. rad .. ' | StrokeWidth ' .. math.max(1, math.floor(5*fade)) .. ' | Stroke Color 255,196,120,' .. math.floor(255*fade) .. ' | Fill Color 0,0,0,0')
                SKIN:Bang('!SetOption', m, 'Shape3', 'Ellipse 48,48,' .. (rad+6) .. ',' .. (rad+6) .. ' | StrokeWidth ' .. math.max(1, math.floor(10*fade)) .. ' | Stroke Color 255,140,60,' .. math.floor(150*fade) .. ' | Fill Color 0,0,0,0')
            end
            SKIN:Bang('!UpdateMeterGroup', 'FavWaves')
            SKIN:Bang('!Redraw')
        end
    end

    -- Ω¯∂»Ãı–¸Õ££∫¡Ω∏ˆº˝Õ∑ΩªÃÊ«·Œ¢Ã¯∂Ø£¨Ã· æø…µ„
    if FIXUI.hovering then
        FIXUI.t = FIXUI.t + 0.033
        local a = math.abs(math.sin(FIXUI.t * 9))
        local b = math.abs(math.sin(FIXUI.t * 9 + 2.2))
        setOpt('FixedBarUp', 'Y', FIXUI.upBase - a * 5 * scale)
        setOpt('FixedBarDown', 'Y', FIXUI.dnBase + b * 5 * scale)
        setOpt('FixedBarUp', 'FontColor', '210,196,255,255')
        setOpt('FixedBarDown', 'FontColor', '210,196,255,255')
        SKIN:Bang('!UpdateMeter', 'FixedBarUp')
        SKIN:Bang('!UpdateMeter', 'FixedBarDown')
        SKIN:Bang('!Redraw')
    else
        setOpt('FixedBarUp', 'Y', FIXUI.upBase)
        setOpt('FixedBarDown', 'Y', FIXUI.dnBase)
    end
    if dragIdx and dragIdx >= 1 then return end
    if NEW_DRAG then return end
    local m = hoverIdx
    if not m or m < 0 then if AUTO.seg then autoReset() end; return end
    local i = cardNote[m]
    local note = i and notes[i]
    if not note then return end
    local w, fs, viewH = textMetrics()
    local h = probeTextH(note, w)
    if h <= viewH + 1 then
        if AUTO.seg then autoReset() end
        return
    end
    if AUTO.m ~= m or not AUTO.seg then
        autoReset()
        AUTO.m = m; AUTO.seg = true; AUTO.off = 0; AUTO.segH = h; AUTO.last = os.clock()
        local seg = note.text
        if note.name == 'ΩÒ»’∑¨æÁ' then seg = seg:gsub(' £¸ ', '#CRLF#') end
        seg = noteSoftBreak(seg)
        setOpt('Text' .. m, 'Text', seg .. '#CRLF#' .. seg)
        SKIN:Bang('!UpdateMeter', 'Text' .. m)
        return
    end
    local now = os.clock()
    local dt = now - (AUTO.last or now)
    AUTO.last = now
    if dt < 0 or dt > 0.5 then dt = 0.032 end
    AUTO.off = AUTO.off + dt * 12 * scale
    if AUTO.off >= AUTO.segH then AUTO.off = 0 end
    setOpt('Text' .. m, 'Y', rnd(40 * scale) - bodyClipTop() - rnd(AUTO.off))
    SKIN:Bang('!UpdateMeter', 'Text' .. m)
    SKIN:Bang('!Redraw')
end

function noteScroll(m, delta)
    m = tonumber(m); delta = tonumber(delta) or 0
    local i = cardNote[m]
    if not i or not notes[i] then return end
    local note = notes[i]
    local w, fs, viewH, lineH = textMetrics()
    local lines = wrapLines(note.text, w, fs)
    local visible = math.max(1, math.floor(viewH / lineH))
    local maxOffset = math.max(0, (#lines - visible) * lineH)
    local cur = tonumber(SCROLL[note]) or 0
    cur = cur + delta * lineH
    if cur < 0 then cur = 0 elseif cur > maxOffset then cur = maxOffset end
    SCROLL[note] = cur
    setOpt('Text' .. m, 'Y', rnd(40 * scale) - bodyClipTop() - cur)
    SKIN:Bang('!UpdateMeter', 'Text' .. m)
    SKIN:Bang('!Redraw')
end


local function updateCard(i, c, r, fixed)
    i = tonumber(i)
    if not i or i < 1 or i > count then return end
    local margin, cardW, gapX, header = metrics()
    local m = i - 1
    cardNote[m] = i
    local x, y
    if fixed then
        x = margin; y = header + (r - 1) * pitch
        setOpt('Card' .. m, 'MouseScrollUpAction', '[!CommandMeasure NoteLua "fixedScroll(-1)"]')
        setOpt('Card' .. m, 'MouseScrollDownAction', '[!CommandMeasure NoteLua "fixedScroll(1)"]')
        setOpt('Card' .. m, 'MouseOverAction',
            '[!CommandMeasure NoteLua "hoverCard(' .. m .. ')"]'
            .. '[!CommandMeasure NoteLua "fixedEnter()"]')
        setOpt('Card' .. m, 'MouseLeaveAction',
            '[!CommandMeasure NoteLua "leaveCard()"]'
            .. '[!CommandMeasure NoteLua "fixedLeave()"]')
    else
        x, y = slotPos(r, c)
    end
    local nth = THEMES[clamp(tonumber(notes[i].theme) or 1, 1, 4)]
    cardShape(m, notes[i].src == 'ai', nth)
    setOpt('Card' .. m, 'X', x); setOpt('Card' .. m, 'Y', y)
    setOpt('CardGlowMask' .. m, 'X', x + rnd(30 * scale)); setOpt('CardGlowMask' .. m, 'Y', y - rnd(10 * scale))
    setOpt('CardBarClip' .. m, 'X', x); setOpt('CardBarClip' .. m, 'Y', y)
    setOpt('CardBar' .. m, 'X', 0); setOpt('CardBar' .. m, 'Y', 0)
    setOpt('CardBar' .. m, 'Container', 'CardBarClip' .. m)
    setOpt('CardBarHit' .. m, 'X', x); setOpt('CardBarHit' .. m, 'Y', y)
    local clipTop = bodyClipTop()
    local clipBot = bodyClipBottomMargin()
    local hh = rnd(26 * scale)
    setOpt('CardImgClip' .. m, 'X', x + 1); setOpt('CardImgClip' .. m, 'Y', y + hh + 1)
    setOpt('CardImgClip' .. m, 'Shape', 'Rectangle 0,0,' .. (cardW - 2) .. ',' .. math.max(4, cardH - hh - 2) .. ',' .. rnd(10 * scale) .. ' | Fill Color 255,255,255,255 | StrokeWidth 0')
    setOpt('CardClip' .. m, 'X', x + 1)
    setOpt('CardClip' .. m, 'Y', y + clipTop)
    setOpt('CardClip' .. m, 'Shape', 'Rectangle 0,0,' .. (cardW - 2) .. ','
        .. math.max(4, cardH - clipTop - clipBot) .. ',' .. rnd(10 * scale)
        .. ' | Fill Color 255,255,255,255 | StrokeWidth 0')
    setOpt('Head' .. m, 'X', x + 1); setOpt('Head' .. m, 'Y', y + 1 + rnd(10 * scale))
    setOpt('Name' .. m, 'X', x + rnd(33 * scale)); setOpt('Name' .. m, 'Y', y + rnd(8 * scale) + rnd(10 * scale) - rnd(3 * scale))
    local delCY = y + rnd(13 * scale) + rnd(10 * scale)
    setOpt('Del' .. m, 'X', x + cardW - rnd(18 * scale)); setOpt('Del' .. m, 'Y', delCY - rnd(1 * scale))
    setOpt('DelBox' .. m, 'X', x + cardW - rnd(18 * scale) - rnd(11 * scale)); setOpt('DelBox' .. m, 'Y', delCY - rnd(11 * scale))
    -- ”–≤ÂÕº ±∏¯’˝Œƒº”√Ë±ﬂ£¨±£÷§—π‘⁄Õº…œ“≤∂¡µ√«Â
    -- À˘”–’˝ŒƒÕ≥“ª√Ë±ﬂ£®µ≠∞◊£¨≤ª‘Ÿ«¯∑÷”–Œﬁ≤ÂÕº£©
    setOpt('Text' .. m, 'StringEffect', 'Border')
    setOpt('Text' .. m, 'FontEffectColor', '0,0,0,60')

    -- ≤ÂÕº£∫’˝ŒƒŒ™ø’ ±µ±¥ÛÕº£¨∑Ò‘Úµ±±ÍÃ‚¿∏Ω«±Í
    local bimg = imgAvailable(notes[i].img)
    local bodyTxt = clean(notes[i].text or '')
    local isEmpty = (bodyTxt == '' or bodyTxt == '(ø’)' or bodyTxt == '–¬±„«©')
    if not bimg and isEmpty then bimg = 'cat' end
    hide('CardImgClip' .. m)
    if bimg then
        local path = SKIN:GetVariable('CURRENTPATH') .. '@Resources\\img\\' .. bimg .. '.png'
        setOpt('Img' .. m, 'ImageName', path)
        if isEmpty then
            local bw = math.max(48, rnd(88 * scale))
            setOpt('Img' .. m, 'W', bw)
            setOpt('Img' .. m, 'H', bw)
            setOpt('Img' .. m, 'Container', '')
            setOpt('Img' .. m, 'X', x + math.floor((cardW - bw) / 2))
            setOpt('Img' .. m, 'Y', y + rnd(26 * scale) + math.floor((cardH - rnd(26 * scale) - bw) / 2))
            setOpt('Img' .. m, 'ImageAlpha', 255)
        else
            -- ”“œ¬Ω«¥ÛÕº£∫”√ CardClip ≤√ºÙ£¨π “‚ÃΩ≥ˆø®∆¨”“œ¬Ω«
            local bb = math.max(72, rnd(108 * scale))
            setOpt('Img' .. m, 'Container', 'CardImgClip' .. m)
            show('CardImgClip' .. m)
            setOpt('Img' .. m, 'W', bb)
            setOpt('Img' .. m, 'H', bb)
            setOpt('Img' .. m, 'X', cardW - rnd(86 * scale) - 1)
            setOpt('Img' .. m, 'Y', cardH - rnd(90 * scale) - (hh + 1))
            setOpt('Img' .. m, 'Container', '')
            setOpt('Img' .. m, 'Container', 'CardImgClip' .. m)
            setOpt('Img' .. m, 'ImageAlpha', 135)
        end
        SKIN:Bang('!UpdateMeter', 'Img' .. m)
        show('Img' .. m)
    else
        hide('Img' .. m)
    end
    local off = tonumber(SCROLL[notes[i]]) or 0
    setOpt('Text' .. m, 'X', rnd(14 * scale) - 1)
    setOpt('Text' .. m, 'Y', rnd(40 * scale) - clipTop - off)
    local bodyT = clean(notes[i].text or '')
    local hasBody = not (bodyT == '' or bodyT == '(ø’)' or bodyT == '–¬±„«©')
    local imgPad = (notes[i].img and hasBody) and rnd(78 * scale) or 0
    setOpt('Text' .. m, 'W', math.max(20, cardW - rnd(28 * scale) - imgPad))
    -- »›∆˜‘≠µ„±‰¡À÷Æ∫Û±ÿ–Î°∏«Âø’ °˙ ‘Ÿ…Ë°π≤≈ª·∞¥–¬‘≠µ„÷ÿÀ„£ª÷ª÷ÿ…ËÕ¨÷µ≤ª…˙–ß
    setOpt('Text' .. m, 'Container', '')
    SKIN:Bang('!UpdateMeter', 'Text' .. m)
    setOpt('Text' .. m, 'Container', 'CardClip' .. m)
    setOpt('Name' .. m, 'Text', notes[i].name)
    local disp = notes[i].text
    if notes[i].name == 'ΩÒ»’∑¨æÁ' then disp = disp:gsub(' £¸ ', '#CRLF#') end
    disp = noteSoftBreak(disp)
    setOpt('Text' .. m, 'Text', disp)
    for _, pfx in ipairs({ 'Card', 'Head', 'Name', 'Del', 'DelBox', 'Text', 'CardGlowMask', 'CardGlow', 'CardBarHit', 'CardImgClip', 'CardBarClip', 'CardBar' }) do
        SKIN:Bang('!UpdateMeter', pfx .. m)
    end
    show('Card' .. m); show('Head' .. m); show('Name' .. m)
    if hoverIdx == m then show('Del' .. m); show('DelBox' .. m) else hide('Del' .. m); hide('DelBox' .. m) end
    show('CardGlowMask' .. m); show('CardGlow' .. m); show('CardBarHit' .. m)
    show('CardBarClip' .. m); show('CardBar' .. m)

    if i == editIdx and editMode == 0 then hide('Text' .. m) else show('Text' .. m) end
    if i == editIdx and editMode == 1 then hide('Name' .. m) else show('Name' .. m) end
end

local function wxFor(c)
    local idx = dateDiff(todayStr(), colDate(c))
    if idx < 0 or idx > 6 then return '°™' end
    local v = SKIN:GetVariable('wx' .. idx)
    if not v or v == '' then return '--' end
    return v
end

local function colLabel(c)
    local d = colDate(c)
    local idx = dateDiff(todayStr(), d)
    if idx == 0 then return 'ΩÒÃÏ ' .. dateLabel(d) end
    if idx == 1 then return '√˜ÃÏ ' .. dateLabel(d) end
    local wd = WEEK[tonumber(os.date('%w', os.time({ year = tonumber(d:sub(1,4)), month = tonumber(d:sub(6,7)), day = tonumber(d:sub(9,10)), hour = 12 }))) + 1] or ''
    return dateLabel(d) .. ' ' .. wd
end

local handleHovering = false
-- Scheme 3c: right-triangle glass wedge + three nested round-cap bars, inner longest -> outer shortest.
-- No fade now: the mask is a solid triangle at all times. Idle = slightly dimmed bars (195/180/165);
-- hover ONLY brightens the bars (255). Background stays static (alpha 34), no halo, no fade toggling.
local function setHandleStyle(hover)
    local acc = C.accent
    local s = scale
    local function q(v) return string.format('%.2f', v * s) end
    setOpt('HandleMask', 'HandleTri', q(28) .. ',0 | LineTo ' .. q(28) .. ',' .. q(28) .. ' | LineTo 0,' .. q(28) .. ' | ClosePath 1')
    setOpt('HandleMask', 'Shape', 'Path HandleTri | Fill Color 255,255,255,255 | StrokeWidth 0')
    -- triangle background hidden: only the three bars remain. A 1x1 alpha-1 base Shape keeps
    -- the Shape2..4 numbering valid (Rainmeter needs a base Shape and contiguous numbering).
    setOpt('Handle', 'Shape', 'Rectangle 0,0,1,1 | Fill Color 0,0,0,1 | StrokeWidth 0')
    -- bars: x+y = 34 / 42 / 50, axis half-extents 7.3 / 4.5 / 1.3 -> visually 24 / 16 / 7 px
    local bars = {
        { 17, 17, 7.3, 195 },
        { 21, 21, 4.5, 180 },
        { 25, 25, 1.3, 165 },
    }
    local bsw = string.format('%.2f', 3.4 * s)
    for i, b in ipairs(bars) do
        local cx, cy, t = b[1], b[2], b[3]
        local x1, y1 = q(cx - t), q(cy + t)
        local x2, y2 = q(cx + t), q(cy - t)
        setOpt('Handle', 'Shape' .. (i + 1), 'Line ' .. x1 .. ',' .. y1 .. ',' .. x2 .. ',' .. y2
            .. ' | StrokeWidth ' .. bsw .. ' | StrokeStartCap Round | StrokeEndCap Round | Stroke Color ' .. acc .. ',' .. (hover and 255 or b[4]))
    end
    for k = 5, 8 do setOpt('Handle', 'Shape' .. k, '') end
end

function handleHover(on)
    handleHovering = (tonumber(on) or 0) ~= 0
    setHandleStyle(handleHovering)
    SKIN:Bang('!UpdateMeter', 'HandleMask')
    SKIN:Bang('!UpdateMeter', 'Handle')
    SKIN:Bang('!Redraw')
end

-- The title itself is the help/settings entry now (the old ? button is hidden).
function titleHelpHover(on)
    local hov = (tonumber(on) or 0) ~= 0
    setOpt('TitleText', 'FontColor', hov and (C.accent .. ',255') or (C.text .. ',255'))
    SKIN:Bang('!UpdateMeter', 'TitleText'); SKIN:Bang('!Redraw')
end

function openHelp()
    -- remember which tab to open; Settings.boot consumes this flag, and an immediate
    -- cross-config command switches tabs if the settings window is already open.
    local p = SKIN:GetVariable('CURRENTPATH') .. '@Resources\\settings_tab.txt'
    local f = io.open(p, 'wb')
    if f then f:write('help\r\n'); f:close() end
    SKIN:Bang('!ActivateConfig', 'FatFishNote\\settings', 'settings.ini')
    SKIN:Bang('!CommandMeasure', 'SettingsLua', "tab('help')", 'FatFishNote\\settings')
end

local function applyTheme()
    local th = themeColors()
    setOpt('WeatherText', 'FontColor', C.accent .. ',255')
    setOpt('AddBtn', 'Shape', 'Ellipse ' .. rnd(17 * scale) .. ',' .. rnd(17 * scale) .. ',' .. rnd(17 * scale) .. ' | Fill Color ' .. th.accent .. ',45 | StrokeWidth 1 | Stroke Color ' .. th.accent .. ',150')
    setHandleStyle(false)
    for i = 0, 5 do setOpt('ColHead' .. i, 'FontColor', th.head); setOpt('ColHead' .. i, 'InlineSetting', 'Color | ' .. C.accent .. ',255'); setOpt('ColHead' .. i, 'InlinePattern', '°§.*') end
    for i = 0, 5 do setOpt('ColWx' .. i, 'FontColor', '' .. C.text .. ',150') end
end

-- NewZone hover animation state (kept before layout so shape resets can zero the phase)
local zoneHoverBits = { zone = false, text = false }
local zoneAnimOn = false
local zoneAnimOffset = 0
local ZONE_ANIM_STEP = 0.096

-- NewZone dashes: pick an integer number of ~9px cycles for the rounded-rect perimeter
-- (5px dash / 4px gap), so the loop closes seamlessly when StrokeDashOffset animates.
local function zoneDashSpec(w, h)
    local R = 8
    local P = 2 * (w - 2 * R) + 2 * (h - 2 * R) + 2 * math.pi * R
    local N = math.max(1, math.floor(P / 9 + 0.5))
    local L = P / N
    local d = (5 / 9) * L / 2
    local g = (4 / 9) * L / 2
    return string.format('StrokeDashes %.3f,%.3f', d, g)
end

local function zoneDashPeriod(w, h)
    local R = 8
    local P = 2 * (w - 2 * R) + 2 * (h - 2 * R) + 2 * math.pi * R
    local N = math.max(1, math.floor(P / 9 + 0.5))
    return (P / N) / 2
end


-- ===== Calendar: compact 3-week view + original full month (C5 page-turn) =====
calExpanded = false
calMove = 0
calAnim = { active = false, step = 0, dir = 1, total = 14 }
calHovering = false
calSpin = -90

function updateCalToggle()
    local s = scale
    local cx, cy = rnd(240 * s), rnd(52 * s)
    local r = math.max(8, rnd(15 * s))
    local hov = calHovering or (calAnim and calAnim.active)
    local acc = C.accent
    local fillA = hov and 62 or 36
    local strokeA = hov and 208 or 136
    local parts = {}
    parts[#parts + 1] = 'Ellipse ' .. cx .. ',' .. cy .. ',' .. r .. ',' .. r
        .. ' | Fill Color ' .. acc .. ',' .. fillA .. ' | StrokeWidth 1 | Stroke Color ' .. acc .. ',' .. strokeA
    -- custom icon: a tiny calendar page. compact = 3 week bars; full = 4x3 month dots
    local pw, ph = rnd(15 * s), rnd(15 * s)
    local px, py = rnd(cx - pw / 2), rnd(cy - ph / 2)
    parts[#parts + 1] = 'Rectangle ' .. px .. ',' .. py .. ',' .. pw .. ',' .. ph .. ',' .. math.max(1, rnd(3.5 * s))
        .. ' | Fill Color 0,0,0,0 | StrokeWidth ' .. math.max(1, rnd(1.1 * s)) .. ' | Stroke Color ' .. acc .. ',' .. (hov and 240 or 196)
    if calExpanded then
        for gy = -1, 1 do
            for gx = -1.5, 1.5, 1 do
                local dx = rnd(cx + gx * 3.25 * s)
                local dy = rnd(cy + gy * 3.25 * s)
                local dr = math.max(1, rnd(1.35 * s))
                parts[#parts + 1] = 'Ellipse ' .. dx .. ',' .. dy .. ',' .. dr .. ',' .. dr .. ' | Fill Color ' .. acc .. ',242 | StrokeWidth 0'
            end
        end
    else
        local widths = { 9, 10.5, 8.5 }
        for bi = 1, 3 do
            local bw = rnd(widths[bi] * s)
            local bh = math.max(1, rnd(1.9 * s))
            local bx = rnd(cx - bw / 2)
            local by = rnd(cy + (bi - 2) * 3.4 * s - bh / 2)
            parts[#parts + 1] = 'Rectangle ' .. bx .. ',' .. by .. ',' .. bw .. ',' .. bh .. ',' .. math.max(1, rnd(0.95 * s))
                .. ' | Fill Color ' .. acc .. ',242 | StrokeWidth 0'
        end
    end
    for k = 1, 18 do
        local key = (k == 1) and 'Shape' or ('Shape' .. k)
        setOpt('CalToggle', key, parts[k] or '')
    end
    SKIN:Bang('!UpdateMeter', 'CalToggle')
    if calHovering then
        setOpt('CalHint', 'X', rnd(265 * s)); setOpt('CalHint', 'Y', rnd(52 * s))
        setOpt('CalHint', 'FontSize', rnd(8 * s))
        setOpt('CalHint', 'Text', calExpanded and ' ’∆Œ™»˝÷‹' or '’πø™»´‘¬')
        show('CalHint')
        SKIN:Bang('!UpdateMeter', 'CalHint')
    else
        hide('CalHint')
    end
end

function updateCalSpin()
    local s = scale
    local active = calHovering or (calAnim and calAnim.active)
    if not active then
        hide('CalSpin')
        SKIN:Bang('!UpdateMeter', 'CalSpin')
        return
    end
    local cx, cy = rnd(240 * s), rnd(52 * s)
    local r = math.max(8, rnd(15 * s))
    local ang = math.rad(calSpin or 0)
    local rr = r * 0.90
    local dx, dy = cx + rr * math.cos(ang), cy + rr * math.sin(ang)
    local dr = math.max(1, rnd(2.3 * s))
    setOpt('CalSpin', 'Shape', 'Ellipse ' .. rnd(dx) .. ',' .. rnd(dy) .. ',' .. dr .. ',' .. dr .. ' | Fill Color ' .. C.accent .. ',245 | StrokeWidth 0')
    show('CalSpin')
    SKIN:Bang('!UpdateMeter', 'CalSpin')
end

function calHover(on)
    calHovering = (tonumber(on) or 0) ~= 0
    if calHovering then calSpin = calSpin or -90 end
    updateCalToggle()
    updateCalSpin()
    SKIN:Bang('!Redraw')
end

function calToggle()
    if calAnim and calAnim.active then return end
    local to = not calExpanded
    calExpanded = to
    calAnim = { active = true, t0 = os.clock(), from = calMove, to = (to and 104 or 0), dir = to and 1 or -1, dur = 0.42 }
    updateCalToggle()
end

function calWheel(d)
    if calAnim and calAnim.active then return end
    d = tonumber(d) or 0
    if d > 0 and not calExpanded then calToggle()
    elseif d < 0 and calExpanded then calToggle() end
end

function layoutCalendar()
    local s = scale
    local offC = -calMove * s + 5 * s   -- compact sheet sits 5px lower than before
    local offF = (104 - calMove) * s
    -- clipping viewport (container) for both calendar sheets; the toggle button lives outside it
    setOpt('CalViewport', 'Shape', 'Rectangle ' .. rnd(20 * s) .. ',0,' .. rnd(200 * s) .. ',' .. rnd(104 * s) .. ' | Fill Color 0,0,0,255 | StrokeWidth 0')
    show('CalViewport')
    SKIN:Bang('!UpdateMeter', 'CalViewport')
    -- transparent hit area over the whole calendar (click = toggle, same as the round button; wheel also works)
    setOpt('CalClick', 'Shape', 'Rectangle ' .. rnd(20 * s) .. ',0,' .. rnd(200 * s) .. ',' .. rnd(104 * s) .. ' | Fill Color 0,0,0,1 | StrokeWidth 0')
    show('CalClick')
    SKIN:Bang('!UpdateMeter', 'CalClick')

    local names = { '“ª', '∂˛', '»˝', 'Àƒ', 'ŒÂ', '¡˘', '»’' }
    local cw, gap = 24, 3
    local x0 = 28

    -- ---------- original full-month sheet (moved down/up as the incoming/outgoing page) ----------
    local first = tonumber(SKIN:GetMeasure('LunarFirst'):GetStringValue()) or 1
    local last = tonumber(SKIN:GetMeasure('LunarLast'):GetStringValue()) or 30
    if last > 31 then last = 31 end
    local blanks = (first - 1) % 7
    local nrows = math.ceil((blanks + last) / 7)
    local ch = 14
    local gapY = 2
    local hdrH = 12
    local y0
    if nrows >= 6 then
        hdrH = 8; ch = 11; gapY = 1; y0 = 10
    else
        if nrows == 5 then ch = 14 end
        local H0 = hdrH + nrows * ch + (nrows - 1) * gapY
        if nrows == 5 then
            y0 = 10
        else
            y0 = math.floor((104 - H0) / 2)
            if y0 < 6 then y0 = 6 end
        end
        if y0 + H0 > 104 then y0 = 104 - H0 end
    end
    local today = tonumber(SKIN:GetVariable('D')) or tonumber(os.date('%d'))
    for i = 0, 6 do
        local m = 'CalW' .. i
        setOpt(m, 'X', rnd((x0 + i * (cw + gap) + cw / 2) * s))
        setOpt(m, 'Y', rnd((y0 + hdrH / 2) * s) + 5 - rnd(7 * s) + rnd(offF))
        setOpt(m, 'FontSize', rnd(8 * s))
        setOpt(m, 'Text', names[i + 1])
        show(m)
    end
    local marks = {}
    for d = 1, 31 do
        local m = 'CalDay' .. (d - 1)
        if d <= last then
            local pos = blanks + d - 1
            local col = pos % 7
            local row = math.floor(pos / 7)
            local dx = (x0 + col * (cw + gap) + cw / 2) * s
            local dy = (y0 + hdrH + row * (ch + gapY) + ch / 2) * s + 10 - rnd(7 * s) + offF
            local isToday = (d == today)
            local ax, ay = rnd(dx), rnd(dy)
            local fs = rnd(8 * s)
            setOpt(m, 'X', ax); setOpt(m, 'Y', ay)
            setOpt(m, 'FontSize', fs)
            setOpt(m, 'FontColor', isToday and (C.accent .. ',255') or ('' .. C.text .. ',220'))
            setOpt(m, 'FontWeight', isToday and 600 or 400)
            setOpt(m, 'Text', tostring(d))
            show(m)
            if isToday then
                local bw = rnd(cw * s)
                local bh = rnd((ch + (nrows >= 6 and 1 or 4)) * s)
                local br = math.min(rnd(5 * s), math.floor(bh / 2))
                local tx, ty = ax + 0.5 * s, ay + (GLYPH_DY[fs] or 0)
                marks[#marks + 1] = 'Rectangle ' .. rnd(tx - bw / 2) .. ',' .. rnd(ty - bh / 2) .. ',' .. bw .. ',' .. bh .. ',' .. br
                    .. ' | Fill Color ' .. C.accent .. ',60 | StrokeWidth ' .. math.max(1, rnd(1 * s)) .. ' | Stroke Color ' .. C.accent .. ',110'
            end
        else
            hide(m)
        end
    end
    for i = 1, 40 do
        local key = (i == 1) and 'Shape' or ('Shape' .. i)
        setOpt('CalMarks', key, i <= #marks and marks[i] or '')
    end
    show('CalMarks')

    -- ---------- compact sheet: big month block over 3-week window ----------
    local monthNum = tonumber(SKIN:GetMeasure('Month'):GetStringValue()) or tonumber(os.date('%m')) or 1
    local yearNum = tonumber(SKIN:GetVariable('Y')) or tonumber(os.date('%Y')) or 2026
    -- baked glowing month image (3x asset 270x144; core ink starts at 14,12 in 1x coords)
    hide('CalMonthBig')
    setOpt('CalMonthGlow', 'ImageName', SKIN:GetVariable('CURRENTPATH') .. '@Resources\\glow\\month_' .. monthNum .. '.png')
    setOpt('CalMonthGlow', 'X', rnd(16 * s))
    setOpt('CalMonthGlow', 'Y', rnd(1 * s - calMove * s))
    setOpt('CalMonthGlow', 'W', rnd(90 * s))
    setOpt('CalMonthGlow', 'H', rnd(48 * s))
    show('CalMonthGlow')
    SKIN:Bang('!UpdateMeter', 'CalMonthGlow')
    setOpt('CalYearSmall', 'X', rnd(214 * s))
    setOpt('CalYearSmall', 'Y', rnd(36 * s + offC))
    setOpt('CalYearSmall', 'FontSize', rnd(8 * s))
    setOpt('CalYearSmall', 'Text', tostring(yearNum))
    setOpt('CalYearSmall', 'FontColor', C.text .. ',150')
    show('CalYearSmall')
    setOpt('CalRule', 'X', rnd(28 * s))
    setOpt('CalRule', 'Y', rnd(35 * s + offC))
    setOpt('CalRule', 'Shape', 'Rectangle 0,0,' .. rnd(186 * s) .. ',' .. math.max(1, rnd(1 * s)) .. ' | Fill Color 255,255,255,40 | StrokeWidth 0')
    show('CalRule')

    for i = 0, 6 do
        local m = 'CalCW' .. i
        setOpt(m, 'X', rnd((x0 + i * (cw + gap) + cw / 2) * s))
        setOpt(m, 'Y', rnd(44 * s + offC))
        setOpt(m, 'FontSize', rnd(8 * s))
        setOpt(m, 'Text', names[i + 1])
        show(m)
    end

    -- current week (Mon-Sun) +/- one week; today is always in the middle row
    local ty, tm, td = todayStr():match('(%d+)-(%d+)-(%d+)')
    local ttime = os.time({ year = tonumber(ty), month = tonumber(tm), day = tonumber(td), hour = 12 })
    local wday = tonumber(os.date('%w', ttime)) or 1
    local monIdx = (wday + 6) % 7
    local start = dateAdd(todayStr(), -(monIdx + 7))
    local curMonthKey = currentMonthKey()
    local fs = rnd(8 * s)
    local cmarks = {}
    for r = 0, 2 do
        for c = 0, 6 do
            local idx = r * 7 + c
            local m = 'CalCD' .. idx
            local ds = dateAdd(start, idx)
            local dd = tonumber(ds:sub(9, 10)) or 1
            local dm = ds:sub(6, 7)
            local cx = rnd((x0 + c * (cw + gap) + cw / 2) * s)
            local cy = rnd((57 + r * 16) * s + offC)
            local isToday = (ds == todayStr())
            setOpt(m, 'X', cx); setOpt(m, 'Y', cy)
            setOpt(m, 'FontSize', fs)
            if isToday then
                setOpt(m, 'FontColor', C.accent .. ',255')
                setOpt(m, 'FontWeight', 600)
            elseif ds:sub(1, 7) ~= curMonthKey then
                setOpt(m, 'FontColor', C.text .. ',88')
                setOpt(m, 'FontWeight', 400)
            elseif r == 1 then
                setOpt(m, 'FontColor', C.text .. ',220')
                setOpt(m, 'FontWeight', 400)
            else
                setOpt(m, 'FontColor', C.text .. ',170')
                setOpt(m, 'FontWeight', 400)
            end
            setOpt(m, 'Text', tostring(dd))
            show(m)
            if isToday then
                local bw, bh = rnd(22 * s), rnd(18 * s)
                local br = math.min(rnd(5 * s), math.floor(bh / 2))
                local tx, tyy = cx + 0.5 * s, cy + (GLYPH_DY[fs] or 0)
                cmarks[#cmarks + 1] = 'Rectangle ' .. rnd(tx - bw / 2) .. ',' .. rnd(tyy - bh / 2) .. ',' .. bw .. ',' .. bh .. ',' .. br
                    .. ' | Fill Color ' .. C.accent .. ',60 | StrokeWidth ' .. math.max(1, rnd(1 * s)) .. ' | Stroke Color ' .. C.accent .. ',110'
            end
        end
    end
    for i = 1, 4 do
        local key = (i == 1) and 'Shape' or ('Shape' .. i)
        setOpt('CalCMarks', key, i <= #cmarks and cmarks[i] or '')
    end
    show('CalCMarks')

    show('CalToggle')
    SKIN:Bang('!UpdateMeterGroup', 'CalAll')
end

layout = function()
    autoReset()
    local margin, cardW, gapX, header, gapY, bottom, ch = metrics()
    baseDate = dateAdd(todayStr(), -page)
    buildColumns()
    pitch = computePitch(rows, ch, header, bottom, gapY)
    cardH = pitch - gapY
    local w = margin * 2 + fixedW() + cols * cardW + (cols - 1) * gapX
    local h = header + rows * cardH + (rows - 1) * gapY + bottom
    SKIN:Bang('!SetVariable', 'SH', h)
    SKIN:Bang('!SetVariable', 'SW', w)
    if bgLedLayout then bgLedLayout(w, h) end
    SKIN:Bang('!SetVariable', 'ROWS', rows)
    SKIN:Bang('!SetVariable', 'COLS', cols)
    applyTheme()
    -- πÃ∂®«¯π«º‹£®µ⁄“ª≤Ω÷ªª≠«¯”Ú£¨≤ªΩ” ˝æ›£©
    local fx, fy = margin, header
    local fw = fixedW() - gapX
    local fh = rows * cardH + (rows - 1) * gapY
    setOpt('FixedBg', 'X', fx); setOpt('FixedBg', 'Y', fy)
    setOpt('FixedBg', 'Shape', 'Rectangle 0,0,' .. fw .. ',' .. fh .. ',' .. rnd(12 * scale)
        .. ' | Fill Color 24,30,48,110 | StrokeWidth ' .. math.max(1, rnd(1 * scale))
        .. ' | Stroke Color 255,255,255,24')
    show('FixedBg')
    setOpt('FixedTitle', 'Text', '≥£◊§')
    setOpt('FixedTitle', 'X', fx + fw / 2)
    setOpt('FixedTitle', 'Y', rnd(104 * scale) + rnd(17 * scale))
    setOpt('FixedTitle', 'FontSize', rnd(11 * scale))
    setOpt('FixedTitle', 'StringAlign', 'CenterCenter')
    setOpt('FixedTitle', 'FontColor', C.text .. ',235')
    show('FixedTitle')
    setOpt('FixedDivider', 'X', fx + fw + rnd(gapX / 2 - 1)); setOpt('FixedDivider', 'Y', fy)
    setOpt('FixedDivider', 'Shape', 'Rectangle 0,0,1,' .. fh .. ',0 | Fill Color 255,255,255,26 | StrokeWidth 0')
    show('FixedDivider')
    -- Õ∏√˜ hover Ãı£∫∏«◊°ø®∆¨”“≤‡µΩ∑÷∏Ùœﬂ÷Æº‰µƒø’œ∂£¨»√Ω¯∂»ÃıÀ˘‘⁄«¯”Ú»‘»ªÀ„°∏‘⁄≥£◊§«¯¿Ô°π
    -- µ„ª˜«¯£∫¥”ø®∆¨”“‘µø™ º£¨œÚ”“∂‡¡Ù 10px£®»‘‘⁄∑÷∏Ùœﬂ◊Û≤‡£©£¨≤¢ø…∞¥ #HITDBG# œ‘ æ≥ˆ¿¥
    local hoverW = math.max(8, rnd(12 * scale))
    local dbgA = (tonumber(SKIN:GetVariable('HITDBG')) or 0) > 0 and 85 or 1
    -- Ω¯∂»ÃıæÕ‘⁄ø®∆¨”“≤‡ø’œ∂µƒ÷–œﬂ…œ£¨≈–∂®«¯“‘À¸Œ™÷––ƒ
    local hoverX = margin + cardW + gapX / 2 - hoverW / 2
    setOpt('FixedHover', 'X', hoverX); setOpt('FixedHover', 'Y', header)
    setOpt('FixedHover', 'Shape', 'Rectangle 0,0,' .. hoverW .. ',' .. fh .. ' | Fill Color ' .. C.accent .. ',' .. dbgA .. ' | StrokeWidth 0')
    show('FixedHover')
    local pw, ph = w - 1, h - 1
    local pr = rnd(16 * scale)
    -- F: author CSS panel background (165deg base + top-right purple radial + top-left blue radial), clipped by a rounded mask
    setOpt('PanelMask', 'Shape', 'Rectangle 0,0,' .. pw .. ',' .. ph .. ',' .. pr .. ' | Fill Color 255,255,255,255 | StrokeWidth 0')
    setOpt('PanelFill', 'Shape', 'Rectangle 0,0,' .. pw .. ',' .. ph .. ',' .. pr .. ' | Fill LinearGradient FBase | StrokeWidth 0')
    setOpt('PanelFill', 'Shape2', 'Ellipse ' .. rnd(0.88 * pw) .. ',' .. rnd(0.12 * ph) .. ',' .. rnd(0.50 * pw) .. ',' .. rnd(0.50 * ph) .. ' | Fill RadialGradient FPurple | StrokeWidth 0')
    setOpt('PanelFill', 'Shape3', 'Ellipse ' .. rnd(0.15 * pw) .. ',' .. rnd(0.18 * ph) .. ',' .. rnd(0.55 * pw) .. ',' .. rnd(0.45 * ph) .. ' | Fill RadialGradient FBlue | StrokeWidth 0')
    setOpt('PanelBorder', 'Shape', 'Rectangle 0,0,' .. pw .. ',' .. ph .. ',' .. pr .. ' | Fill Color 0,0,0,0 | StrokeWidth 1 | Stroke Color 255,255,255,36')
    setOpt('PanelBorder', 'Shape2', 'Rectangle 2,1,' .. math.max(1, pw - 4) .. ',1,0 | Fill Color 255,255,255,31 | StrokeWidth 0')
    local mg = rnd(28 * scale)
    setOpt('TitleText', 'X', w / 2 - rnd(15 * scale)); setOpt('TitleText', 'Y', rnd(24 * scale) + rnd(5 * scale)); setOpt('TitleText', 'FontSize', rnd(17 * scale)); setOpt('TitleText', 'StringAlign', 'CenterCenter')
    -- Title glow: one baked PNG (407x132 @2.5x), glyph centre sits 23.8px below frame top @1x
    local tgw = rnd(407 * scale / 2.5); local tgh = rnd(132 * scale / 2.5)
    setOpt('TitleGlow', 'W', tgw); setOpt('TitleGlow', 'H', tgh)
    setOpt('TitleGlow', 'X', rnd(w / 2 - tgw / 2 - 15 * scale)); setOpt('TitleGlow', 'Y', rnd(5 * scale))
    setOpt('FavBtn', 'X', rnd(w / 2 + 71 * scale)); setOpt('FavBtn', 'Y', rnd(24 * scale) + rnd(5 * scale)); setOpt('FavBtn', 'FontSize', rnd(21 * scale))
    setOpt('FavPulseMask', 'X', rnd(w / 2 + 71 * scale) - 48)
    setOpt('FavPulseMask', 'Y', rnd(24 * scale) + rnd(5 * scale) - 48)
    setOpt('FavLed', 'X', rnd(w / 2 + 71 * scale) - 48)
    setOpt('FavLed', 'Y', rnd(24 * scale) + rnd(5 * scale) - 48)
    show('FavPulseMask')
    hide('HelpBtn'); hide('HelpGlyph')


    setOpt('ClockText', 'X', w - rnd(28 * scale)); setOpt('ClockText', 'StringAlign', 'RightTop'); setOpt('ClockText', 'Y', rnd(3 * scale)); setOpt('ClockText', 'FontSize', rnd(26 * scale)); setOpt('ClockText', 'StringAlign', 'RightTop'); setOpt('ClockText', 'W', rnd(140 * scale))
    -- Baked clock digits (2.5x assets; advance 52, colon 21, pad 25, frame 102x119, colon 71x119)
    local glkA, glkC, glkP, glkW, glkCW, glkH = 52, 21, 25, 102, 71, 119
    local glkK = scale * 1.5 / 2.5
    local glkAS, glkCS, glkPS = rnd(glkA * glkK), rnd(glkC * glkK), rnd(glkP * glkK)
    local glkWS, glkCWS, glkHS = rnd(glkW * glkK), rnd(glkCW * glkK), rnd(glkH * glkK)
    local glkRight = w - rnd(28 * scale)
    local glkStart = glkRight - (4 * glkAS + glkCS)
    local glkTop = rnd(1 * scale)
    local glkNames = { 'ClockDigit0', 'ClockDigit1', 'ClockColon', 'ClockDigit2', 'ClockDigit3' }
    local glkXs = { glkStart - glkPS, glkStart + glkAS - glkPS, glkStart + 2 * glkAS - glkPS, glkStart + 2 * glkAS + glkCS - glkPS, glkStart + 3 * glkAS + glkCS - glkPS }
    for gi = 1, 5 do
        local gnm = glkNames[gi]
        setOpt(gnm, 'X', glkXs[gi]); setOpt(gnm, 'Y', glkTop)
        setOpt(gnm, 'W', gi == 3 and glkCWS or glkWS); setOpt(gnm, 'H', glkHS)
        show(gnm)
    end
    setOpt('DateText', 'X', w - rnd(28 * scale)); setOpt('DateText', 'Y', rnd(50 * scale)); setOpt('DateText', 'FontSize', rnd(9 * scale)); setOpt('DateText', 'StringAlign', 'RightTop'); setOpt('DateText', 'W', rnd(140 * scale))
    hide('DateText')
    setOpt('AddBtn', 'X', w - rnd(61 * scale)); setOpt('AddBtn', 'Y', rnd(15 * scale)); hide('AddBtn'); hide('AddText')
    setOpt('AddText', 'X', w - rnd(44 * scale)); setOpt('AddText', 'Y', rnd(31 * scale)); setOpt('AddText', 'FontSize', rnd(15 * scale))
    -- ∑≠“≥º˝Õ∑∂‘≥∆º–◊° ±º‰¡–£∫◊Ûº˝Õ∑Ã˘ ±º‰¡–◊Û‘µ£¨”“º˝Õ∑Ã˘”“‘µ£¨≤ª‘Ÿ∂•µΩ¥∞ø⁄±ﬂ
    local prevX = margin + fixedW() - rnd(18 * scale) + rnd(20 * scale)
    -- keep both arrows together on the left; circle stays 4px from < ; only the > glyph is nudged right inside its circle
    local nextX = prevX + rnd(28 * scale)
    local nextGlyphDX = rnd(1 * scale)
    -- arrows: hide the unavailable side; active ones are soft round ghost buttons
    local arrowY = rnd(116 * scale)
    local arrowTY = arrowY + rnd(6 * scale)
    local circleCY = arrowY + rnd(7 * scale)
    local arrowD = rnd(24 * scale)
    local arrowH = rnd(12 * scale)
    local arrowR = rnd(12 * scale)
    local canPrev = page < PAGE_MAX
    local canNext = page > 0
    setOpt('PrevBtn', 'X', prevX); setOpt('PrevBtn', 'Y', arrowTY); setOpt('PrevBtn', 'FontSize', rnd(16 * scale))
    setOpt('NextBtn', 'X', nextX + nextGlyphDX); setOpt('NextBtn', 'Y', arrowTY); setOpt('NextBtn', 'FontSize', rnd(16 * scale))
    setOpt('PrevBtn', 'FontColor', C.accent .. ',240')
    setOpt('NextBtn', 'FontColor', C.accent .. ',240')
    setOpt('PrevBg', 'X', prevX - arrowH); setOpt('PrevBg', 'Y', circleCY - arrowH)
    setOpt('NextBg', 'X', nextX - arrowH); setOpt('NextBg', 'Y', circleCY - arrowH)
    setOpt('PrevBg', 'Shape', 'Rectangle 0,0,' .. arrowD .. ',' .. arrowD .. ',' .. arrowR .. ' | Fill Color ' .. C.accent .. ',18 | StrokeWidth 1 | Stroke Color ' .. C.accent .. ',80')
    setOpt('NextBg', 'Shape', 'Rectangle 0,0,' .. arrowD .. ',' .. arrowD .. ',' .. arrowR .. ' | Fill Color ' .. C.accent .. ',18 | StrokeWidth 1 | Stroke Color ' .. C.accent .. ',80')
    setOpt('PrevHit', 'X', prevX - arrowH); setOpt('PrevHit', 'Y', circleCY - arrowH)
    setOpt('NextHit', 'X', nextX - arrowH); setOpt('NextHit', 'Y', circleCY - arrowH)
    setOpt('PrevHit', 'Shape', 'Rectangle 0,0,' .. arrowD .. ',' .. arrowD .. ',' .. arrowR .. ' | Fill Color 0,0,0,1 | StrokeWidth 0')
    setOpt('NextHit', 'Shape', 'Rectangle 0,0,' .. arrowD .. ',' .. arrowD .. ',' .. arrowR .. ' | Fill Color 0,0,0,1 | StrokeWidth 0')
    if canPrev then show('PrevBg'); show('PrevBtn'); show('PrevHit') else hide('PrevBg'); hide('PrevBtn'); hide('PrevHit') end
    if canNext then show('NextBg'); show('NextBtn'); show('NextHit') else hide('NextBg'); hide('NextBtn'); hide('NextHit') end
    setOpt('TopDivider', 'Shape', 'Rectangle 0,0,' .. (w - 2 * margin) .. ',1 | Fill Color 255,255,255,18 | StrokeWidth 0')
    setOpt('TopDivider', 'X', margin); setOpt('TopDivider', 'Y', rnd(104 * scale))
    show('TopDivider')
    show('TopDivider')
    -- Àı∑≈/≤ºæ÷
    local hpx, hpy = w - rnd(36 * scale), h - rnd(36 * scale)   -- 28x28 canvas, 8px inset from board edge
    setOpt('HandleMask', 'X', hpx); setOpt('HandleMask', 'Y', hpy)
    setOpt('Handle', 'X', 0); setOpt('Handle', 'Y', 0)   -- first content meter is relative to container top-left
    -- hit zone: 26x26 corner box, but L-shaped so it never overlaps the card corner,
    -- which now reaches local (6,6) of the box after the 22px margins.
    setOpt('HandleHit', 'X', w - rnd(28 * scale)); setOpt('HandleHit', 'Y', h - rnd(28 * scale))
    local hh6, hh20, hh26 = rnd(6 * scale), rnd(20 * scale), rnd(26 * scale)
    setOpt('HandleHit', 'Shape', 'Rectangle ' .. hh6 .. ',0,' .. hh20 .. ',' .. hh26 .. ' | Fill Color 0,0,0,1 | StrokeWidth 0')
    setOpt('HandleHit', 'Shape2', 'Rectangle 0,' .. hh6 .. ',' .. hh6 .. ',' .. hh20 .. ' | Fill Color 0,0,0,1 | StrokeWidth 0')
    show('HandleMask'); show('Handle'); show('HandleHit')
    setOpt('CopyCatcher', 'Shape', 'Rectangle 0,0,' .. w .. ',' .. h .. ' | Fill Color 0,0,0,1 | StrokeWidth 0')
    -- ∂•≤ø≈©¿˙––£∫«ø÷∆∞¥°∏ΩÒÃÏ°π÷ÿÀ„£¨≤ª ‹∑≠“≥/—°÷–»’∆⁄”∞œÏ
    SKIN:Bang('!UpdateMeasure', 'LunarParent')
    SKIN:Bang('!UpdateMeasure', 'LunarDate')
    SKIN:Bang('!UpdateMeasure', 'LunarTerm')
    local lunar = SKIN:GetMeasure('LunarDate'):GetStringValue()
    local fest = holidayOf(os.date('%Y-%m-%d'))
    local term = SKIN:GetMeasure('LunarTerm'):GetStringValue()
    term = tostring(term or ''):gsub('%s*µ⁄%d+ÃÏ%s*', ''):gsub('%s+$', '')
    local extra = ''
    if fest ~= '' and term ~= '' and fest ~= term then extra = fest .. ' °§ ' .. term
    elseif fest ~= '' then extra = fest
    else extra = term end
    -- merged row: date + weekday + lunar (+ holiday/solar term); weather stays its own row
    local dateStr = tostring(SKIN:GetMeasure('Date'):GetStringValue() or '')
    local wdStr = tostring(SKIN:GetMeasure('Weekday'):GetStringValue() or '')
    local lunarText = dateStr .. ' ' .. wdStr .. ' °§ ' .. (lunar or '') .. (extra ~= '' and (' °§ ' .. extra) or '')

    setOpt('LunarLine', 'Text', lunarText)
    SKIN:Bang('!SetVariable', 'lunarText', lunarText)
    marqueeMeasure()
    SKIN:Bang('!UpdateMeter', 'WeatherText')
    show('LunarLine')
    layoutCalendar()
    updateCalToggle()
    updateCalSpin()
    -- ¡–Õ∑”Îœﬂ
    local chh = rnd(40 * scale)
    local topBar = rnd(104 * scale)
    for i = 0, 5 do
        local m = 'ColHead' .. i
        local wm = 'ColWx' .. i
        if i < cols then
            local cx = margin + fixedW() + i * (cardW + gapX) + cardW / 2
            setOpt(m, 'X', cx); setOpt(m, 'Y', topBar + rnd(5 * scale))
            setOpt(m, 'H', rnd(30 * scale))
            setOpt(m, 'FontSize', rnd(9 * scale))
            local hol = holidayOf(colDate(i + 1))
            setOpt(m, 'Text', colLabel(i + 1) .. (hol ~= '' and (' °§ ' .. hol) or ''))
            if colDate(i + 1) == todayStr() then setOpt(m, 'FontColor', C.accent .. ',255') else setOpt(m, 'FontColor', '' .. C.text .. ',204') end
            setOpt(wm, 'X', cx); setOpt(wm, 'Y', topBar + rnd(30 * scale))
            setOpt(wm, 'FontSize', rnd(8 * scale))
            setOpt(wm, 'Text', wxFor(i + 1))
            show(m); show(wm)
            hide('ColFest' .. i)
        else
            for _, nm in ipairs({ m, wm, 'ColFest' .. i }) do
                hide(nm)
                setOpt(nm, 'X', -500); setOpt(nm, 'Y', -500)
                SKIN:Bang('!UpdateMeter', nm)
            end
        end
    end
    for i = 0, 4 do
        local m = 'Divider' .. i
        if i < cols - 1 then
            local dh = h - bottom - header
            if dh < 1 then dh = 1 end
            setOpt(m, 'Shape', 'Rectangle 0,0,1,' .. dh .. ' | Fill Color 255,255,255,24 | StrokeWidth 0')
            setOpt(m, 'X', margin + fixedW() + (i + 1) * (cardW + gapX) - math.floor(gapX / 2))
            setOpt(m, 'Y', header)
            show(m)
        else
            hide(m)
        end
    end
    -- ===== ◊‘∂Ø±„«©“÷÷∆√Ê∞Â =====
    do
        if SKIPUI and SKIPUI.open and SKIPUI.col and SKIPUI.col >= 1 and SKIPUI.col <= cols then
            local c = SKIPUI.col
            local d = colDate(c)
            local list = rulesForDate(d)
            local pad = rnd(12 * scale)
            local rowH = rnd(22 * scale)
            local pw = rnd(184 * scale)
            local ph = rnd(30 * scale) + math.max(1, #list) * rowH + rnd(26 * scale)
            local colX = margin + fixedW() + (c - 1) * (cardW + gapX)
            local px = math.floor(colX + (cardW - pw) / 2)
            if px + pw > w - 4 then px = w - pw - 4 end
            if px < 4 then px = 4 end
            local py = topBar + rnd(38 * scale)
            if py + ph > h - 4 then py = math.max(4, h - ph - 4) end
            show('SkipMask')
            setOpt('SkipMask', 'W', w); setOpt('SkipMask', 'H', h)
            setOpt('SkipMask', 'Shape', 'Rectangle 0,0,' .. w .. ',' .. h .. ' | Fill Color 0,0,0,1 | StrokeWidth 0')
            setOpt('SkipPanelBg', 'X', px); setOpt('SkipPanelBg', 'Y', py)
            setOpt('SkipPanelBg', 'Shape', 'Rectangle 0,0,' .. pw .. ',' .. ph .. ',' .. rnd(10 * scale) .. ' | Fill Color 26,30,50,242 | StrokeWidth 1 | Stroke Color ' .. C.accent .. ',90')
            show('SkipPanelBg')
            setOpt('SkipPanelTitle', 'X', px + pad); setOpt('SkipPanelTitle', 'Y', py + rnd(9 * scale)); setOpt('SkipPanelTitle', 'FontSize', rnd(10 * scale))
            setOpt('SkipPanelTitle', 'Text', dateLabel(d) .. ' °§ ◊‘∂Ø±„«©')
            show('SkipPanelTitle')
            for k = 0, 3 do
                local m = 'SkipRow' .. k
                local it = list[k + 1]
                if it then
                    local on = autoskips[d .. '|' .. it.name] or autoskips[d]
                    setOpt(m, 'X', px + pad); setOpt(m, 'Y', py + rnd(32 * scale) + k * rowH); setOpt(m, 'FontSize', rnd(9 * scale))
                    setOpt(m, 'Text', (on and '°¡  ' or '°Ò  ') .. it.name)
                    setOpt(m, 'FontColor', on and '150,146,178,200' or (C.text .. ',255'))
                    show(m)
                else
                    hide(m)
                end
            end
            if #list == 0 then
                setOpt('SkipHint', 'X', px + pad); setOpt('SkipHint', 'Y', py + rnd(32 * scale)); setOpt('SkipHint', 'FontSize', rnd(8 * scale))
                setOpt('SkipHint', 'Text', '’‚“ªÃÏ√ª”–◊‘∂ØπÊ‘Ú')
                show('SkipHint')
                hide('SkipAllBtn')
            else
                local allOn = autoskips[d]
                setOpt('SkipAllBtn', 'X', px + pad); setOpt('SkipAllBtn', 'Y', py + rnd(32 * scale) + #list * rowH + rnd(4 * scale)); setOpt('SkipAllBtn', 'FontSize', rnd(9 * scale))
                setOpt('SkipAllBtn', 'Text', allOn and 'ª÷∏¥’˚»’◊‘∂Ø±„«©' or '’˚»’“÷÷∆')
                setOpt('SkipAllBtn', 'FontColor', allOn and '255,180,120,255' or '190,184,220,220')
                show('SkipAllBtn')
                hide('SkipHint')
            end
        else
            hide('SkipMask')
            hide('SkipPanelBg'); hide('SkipPanelTitle')
            for k = 0, 3 do hide('SkipRow' .. k) end
            hide('SkipAllBtn'); hide('SkipHint')
        end
    end

    -- ø®∆¨
    for i = 1, MAXN do hideCard(i) end
    for cc = 1, cols do
        for rr, idx in ipairs(colLists[cc] or {}) do
            if idx == dragIdx and not pending then hideCard(idx) else updateCard(idx, cc, rr) end
        end
    end
    -- πÃ∂®«¯£∫∞¥Œƒº˛À≥–Ú°¢√ø––“ª’≈
    do
        local maxS = math.max(0, fixedCount() - math.max(1, rows))
        if FIXUI.scroll > maxS then FIXUI.scroll = maxS end
        if FIXUI.scroll < 0 then FIXUI.scroll = 0 end
        local k = 0
        for i = 1, count do
            if notes[i].pin then
                k = k + 1
                local rr = k - FIXUI.scroll
                if rr >= 1 and rr <= rows then updateCard(i, 1, rr, true) else hideCard(i) end
            end
        end
        fixedPaint()
    end
    if count == 0 then
        setOpt('EmptyHint', 'X', w / 2); setOpt('EmptyHint', 'Y', header + cardH / 2)
        setOpt('EmptyHint', 'FontSize', rnd(11 * scale))
        show('EmptyHint')
    else
        hide('EmptyHint')
    end
    setOpt('Hint', 'X', w / 2); setOpt('Hint', 'Y', h - rnd(14 * scale)); setOpt('Hint', 'FontSize', rnd(8 * scale))
    -- £´ ∞¥≈•◊¥Ã¨£∫30 ’≈¬˙ / ¿˙ ∑“≥ Ω˚”√
    if count >= MAXN then
        setOpt('AddBtn', 'Shape', 'Ellipse ' .. rnd(17 * scale) .. ',' .. rnd(17 * scale) .. ',' .. rnd(17 * scale) .. ' | Fill Color 110,110,120,30 | StrokeWidth 1 | Stroke Color 150,150,160,90')
        setOpt('AddText', 'FontColor', '120,120,130,140')
    else
        setOpt('AddText', 'FontColor', '' .. C.text .. ',255')
    end
    -- ±ÍÃ‚œ¬µƒ–¬Ω®«¯
    local zw = rnd(160 * scale)
    local zh = rnd(40 * scale)
    local calRight = rnd((28 + 7 * 24 + 6 * 3 + 12) * scale)
    local zx = math.max(calRight, rnd(w / 2 - zw / 2))
    if zx + zw > w - rnd(28 * scale) then zx = w - rnd(28 * scale) - zw end
    local zy = rnd(58 * scale)
    setOpt('NewZone', 'X', zx); setOpt('NewZone', 'Y', zy)
    setOpt('NewZone', 'Shape', 'Rectangle 0,0,' .. zw .. ',' .. zh .. ',8 | Fill Color ' .. C.accent .. ',38 | StrokeWidth 2 | Stroke Color ' .. C.accent .. ',110 | ' .. zoneDashSpec(zw, zh))
    zoneAnimOffset = 0
    setOpt('NewZoneText', 'X', zx + zw / 2); setOpt('NewZoneText', 'Y', zy + rnd(20 * scale))
    setOpt('NewZoneHint', 'X', w / 2); setOpt('NewZoneHint', 'Y', zy + rnd(25 * scale)); setOpt('NewZoneHint', 'FontSize', rnd(7 * scale))
    setOpt('NewZoneText', 'FontSize', rnd(10 * scale))
    setOpt('NewZoneText', 'FontWeight', 600)
    setOpt('NewZoneText', 'FontColor', C.accent .. ',255')
    hide('NewZoneHint')
    lastZone = { x = zx, y = zy, w = zw, h = zh }
    show('NewZone'); show('NewZoneText')
    -- ”“¿∏¡Ω––£® ±÷”œ¬∑Ω£¨”“∂‘∆Î£©
    -- ”“¿∏∂®Œª”… marqueeApply Õ≥“ª¥¶¿Ì
    ring()
    local gk = cols .. 'x' .. rows
    if gk ~= lastGrid then lastGrid = gk; writeAll() end
    SKIN:Bang('!Update')
    SKIN:Bang('!Redraw')
end


--  ˝æ›≤„÷ÿ‘ÿ£∫Õ‚≤ø∏ƒ¡À notes.txt ÷Æ∫Ûµ˜”√£¨≤ª”√À¢–¬∆§∑Ù
function reloadNotes()
    local d = readAll()
    if d then
        local list, gc, gr, gs, gt, gp = parse(d)
        notes = list; count = #notes
        if gc then cols = clamp(gc, 2, MAX_COLS) end
        if gr then gridRows = math.max(1, gr) end
        if gs then scale = clamp(gs, SCALE_MIN, SCALE_MAX) end
        if gt then theme = clamp(gt, 1, 4) end
        if gp then page = clamp(gp, 0, PAGE_MAX) end
    end
    layout()
    local ms = maxScaleFor(rows)
    if scale > ms + 1e-6 then scale = ms; layout() end
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
    return count
end

-- targetCell µƒ∞¸◊∞£∫ƒø±Í¡–/––‘ΩΩÁ ±À¸ª·œ»Ω®¡–/Ω®––≤¢∑µªÿ -1£¨
-- ’‚¿Ô∏∫‘ layout() ∫Û‘ŸÀ„“ª¥Œ°£À˘”–Õœ◊ß¬∑æ∂Õ≥“ª◊ﬂ’‚∏ˆ£¨±‘Ÿ∏˜–¥“ª±È°£

function targetCellSmart(x, y)
    local c, r, ok = targetCell(x, y)
    if ok and (not c or c < 1 or not r or r < 1) then
        layout()
        if favOpen then favMaskFit() end
        c, r, ok = targetCell(x, y)
    end
    return c, r, ok
end


-- Board native tooltips: all card/global hints live in the settings Help tab now.
-- Only the five icon-button hints can be re-enabled by the switch (hints.txt = 1).
local boardHintTipsOn = false
local BOARD_MIN_TIPS = { 'AddBtn', 'PrevHit', 'NextHit', 'FavBtn', 'HandleHit' }
local function applyBoardHintTips()
    for _, nm in ipairs(BOARD_MIN_TIPS) do
        SKIN:Bang('!SetOption', nm, 'ToolTipHidden', boardHintTipsOn and '0' or '1')
        SKIN:Bang('!UpdateMeter', nm)
    end
end
function reloadHints()
    local p = SKIN:GetVariable('CURRENTPATH') .. '@Resources\\hints.txt'
    local f = io.open(p, 'rb')
    local d = ''
    if f then d = f:read('*a') or ''; f:close() end
    boardHintTipsOn = (tostring(d):sub(1, 1) == '1')
    applyBoardHintTips()
    SKIN:Bang('!Redraw')
end

function boot()
    loadPalette()

    resolvePaths()
    reloadHints()
    loadAuto()
    notes = {}; count = 0; cols = 2; gridRows = 1; scale = 1; page = 0; theme = 1
    local d = readAll()
    if d then
        local list, gc, gr, gs, gt, gp = parse(d)
        notes = list; count = #notes
        if gc then cols = clamp(gc, 2, MAX_COLS) end
        if gr then gridRows = math.max(1, gr) end
        if gs then scale = clamp(gs, SCALE_MIN, SCALE_MAX) end
        if gt then theme = clamp(gt, 1, 4) end
        if gp then page = clamp(gp, 0, PAGE_MAX) end
    end
    if count == 0 and (not d or not d:find('#FatFishNote')) then
        local b = readBak()
        if b then
            local lb = parse(b)
            if #lb > 0 then
                notes = lb; count = #lb
                writeRaw(serialize())
                log('notes.txt Œ™ø’ªÚ∏Ò Ω∑«∑®£¨“—¥” notes.bak ª÷∏¥ ' .. count .. ' Ãı')
            end
        end
    end
    local pruned = prune()
    count = #notes
    if pruned > 0 then writeRaw(serialize()) end
    for i = 1, count do
        if not notes[i].date or notes[i].date == '' then notes[i].date = todayStr() end
        if not notes[i].name or notes[i].name == '' then notes[i].name = defaultName() end
        if not notes[i].text or notes[i].text == '' then notes[i].text = '(ø’)' end
        if notes[i].src ~= 'ai' and notes[i].src ~= 'auto' then notes[i].src = 'user' end
    end
    --  ◊¥Œ«®“∆ v1/v2 °˙ v3 –¥ªÿ
    if d and not d:find('v3') then writeAll() end
    sel = count > 0 and 1 or -1
    dragIdx = -1; editIdx = -1; scaling = false
    toloday = todayStr()
    booted = true
    -- ¡¢º¥∆Ù”√≤¢◊•»°ÃÏ∆¯£¨±‹√‚ ◊∆¡Õ£‘⁄ --°„
    SKIN:Bang('!EnableMeasure', 'MeasureWeather')
    SKIN:Bang('!CommandMeasure', 'MeasureWeather', 'Update')
    layout()
    -- ‰∏äÈôêÊåâÂÆûÈôÖË°åÊï∞ÁÆóÔºöÊóßÁâà ceil(count/cols) Êää 15 Êù° 2 Âàó‰º∞Êàê 8 Ë°åÔºå2560x1440 ‰∏äÂè™ËÉΩÂà∞Á∫¶ 1.2 ÂÄç
    do
        local ms = maxScaleFor(rows)
        if scale > ms + 1e-6 then scale = ms; layout() end
    end
    SKIN:Bang('!CommandMeasure', 'AutoTimer', 'Execute 1')
    BOOTED = true
    imgReload()
    if not io.open(imgDir() .. 'list.txt', 'rb') then imgScan() end
end

local function canEdit() return true end -- history pages are fully editable; boardLocked() still guards drag/page/scale

function add()
    if count >= MAXN or not canEdit() then return end
    count = count + 1
    notes[count] = { date = todayStr(), name = defaultName(), text = '–¬±„«©', src = 'user' }
    sel = count
    writeAll()
    layout()
    edit(count)
end

function del(i)
    if cardClicksLocked() then return end
    i = tonumber(i) or sel
    if not canEdit() then return end
    if i < 1 or i > count then return end
    if notes[i].src == 'auto' then
        local nm = notes[i].name
        if nm and nm ~= '' then autoskips[notes[i].date .. '|' .. nm] = true
        else autoskips[notes[i].date] = true end
    end
    table.remove(notes, i)
    count = count - 1
    gridRows = math.max(1, math.ceil(count / cols))
    if count == 0 then sel = -1 else sel = math.min(i, count) end
    editIdx = -1
    writeAll()
    layout()
end

function copy(i)
    i = tonumber(i) or sel
    if not canEdit() then return end
    if i < 1 or i > count or count >= MAXN then return end
    count = count + 1
    table.insert(notes, i + 1, { date = notes[i].date, name = defaultName(), text = notes[i].text, src = notes[i].src, theme = notes[i].theme, img = notes[i].img })
    sel = i + 1
    writeAll(); layout()
end

function top(i)
    i = tonumber(i) or sel
    if not canEdit() then return end
    if i < 1 or i > count or i == count then return end
    local t = table.remove(notes, i)
    notes[count] = t
    sel = count
    writeAll(); layout()
end

function raise(i)
    i = tonumber(i) or sel
    if not canEdit() then return end
    if i < 1 or i >= count then return end
    notes[i], notes[i + 1] = notes[i + 1], notes[i]
    sel = i + 1
    writeAll(); layout()
end

function lower(i)
    i = tonumber(i) or sel
    if not canEdit() then return end
    if i < 2 or i > count then return end
    notes[i], notes[i - 1] = notes[i - 1], notes[i]
    sel = i - 1
    writeAll(); layout()
end


function pagePrev()
    if boardLocked() then return end
    if page < PAGE_MAX then page = page + 1; writeAll(); layout(); autoGen() end
end
function pageNext()
    if boardLocked() then return end
    if page > 0 then page = page - 1; writeAll(); layout(); autoGen() end
end

function pageArrowHover(which, on)
    local isPrev = which == 'prev'
    local active = isPrev and page < PAGE_MAX or ((not isPrev) and page > 0)
    if not active then return end
    local bg = isPrev and 'PrevBg' or 'NextBg'
    local btn = isPrev and 'PrevBtn' or 'NextBtn'
    local d = rnd(24 * scale); local r = rnd(12 * scale)
    local fillA = on and 46 or 18
    local strokeA = on and 190 or 80
    setOpt(bg, 'Shape', 'Rectangle 0,0,' .. d .. ',' .. d .. ',' .. r .. ' | Fill Color ' .. C.accent .. ',' .. fillA .. ' | StrokeWidth 1 | Stroke Color ' .. C.accent .. ',' .. strokeA)
    setOpt(btn, 'FontColor', C.accent .. ',' .. (on and 255 or 240))
    SKIN:Bang('!UpdateMeter', bg); SKIN:Bang('!UpdateMeter', btn); SKIN:Bang('!Redraw')
end

function setTheme(n)
    n = tonumber(n) or 1
    theme = clamp(n, 1, 4)
    writeAll(); layout()
end

--  Û±Í–¸Õ£‘⁄±„«©√˚øÚ…œ ±œ‘ æ≈‰…´µ„
local SWCOL = { '101,220,213', '110,160,255', '160,130,255', '240,170,110' }
local swPending = nil
local SWOWN = -1


-- ===== Õœ◊ß =====
function noteAccentColor(n, fallbackCol)
    if n and n.src == 'ai' then return C.accentBlue end
    local nth = n and tonumber(n.theme)
    if nth then
        local th = THEMES[clamp(nth, 1, 4)]
        if th and th.accent then return th.accent end
    end
    return fallbackCol or C.accentBlue
end
-- ===== unified drop model (2026-12-21) =====
-- Date-column drops use an insertion position instead of swapping cards:
--   upper half of a target card -> insert before it
--   lower half of a target card -> insert after it (new row when it is the last)
--   empty/new row -> put it on that row
-- Insertion is visualised with a thin accent line between rows (DropHint),
-- not a full-card highlight.
-- Card clicks stay locked only while a drag state is actually active. There is
-- no post-drop cooldown: clearing the drag state immediately unlocks every card.
function cardClicksLocked()
    if NEW_DRAG then return true end
    if dragIdx and dragIdx >= 1 then return true end
    if COPY and COPY.idx then return true end
    if FAVUI and (FAVUI.drag or FAVUI.favCopy) then return true end
    return false
end
function sourceSlotOf(i)
    local n = notes[i]
    if not n then return nil end
    if n.pin then
        local k = 0
        for idx = 1, count do
            if notes[idx] and notes[idx].pin then
                k = k + 1
                if idx == i then return 'fixed', k end
            end
        end
        return 'fixed', k
    end
    for cc = 1, cols do
        for rr, idx in ipairs(colLists[cc] or {}) do
            if idx == i then return 'date', cc, rr end
        end
    end
    return nil
end
function sourceIsTargetSlot(i, c, r, fixedSlot)
    local kind, a, b = sourceSlotOf(i)
    if kind == 'fixed' then return fixedSlot ~= nil and fixedSlot == a end
    if kind == 'date' then return c ~= nil and r ~= nil and c == a and r == b end
    return false
end
function targetHasCard(c, r)
    local list = colLists[c]
    return list ~= nil and list[r] ~= nil
end
function insertRowAt(c, r, y)
    if not c or not r then return r end
    if not targetHasCard(c, r) then return r end
    local _, _, _, header, gapY = metrics()
    local top = header + (r - 1) * pitch
    local mid = top + (pitch - gapY) / 2
    if (tonumber(y) or 0) >= mid then return r + 1 end
    return r
end
-- Where an inserted (copy/new) card will actually land: an empty column is always top row (1),
-- and a drop below the last card clamps to the end of that column.
function landingRowForInsert(c, r, y)
    local list = colLists[c]
    local n = list and #list or 0
    if n == 0 then return 1 end
    local ir = insertRowAt(c, r, y) or r or 1
    if ir < 1 then ir = 1 elseif ir > n + 1 then ir = n + 1 end
    return ir
end

-- Final row a moved note will occupy (after removing its source from the same column).
function moveLandingRow(from, c, r, y)
    local kind, sc, sr = sourceSlotOf(from)
    local list = colLists[c]
    local n = list and #list or 0
    if not (kind == 'date' and sc == c) then
        return landingRowForInsert(c, r, y)
    end
    local raw = tonumber(r) or 1
    local ir = insertRowAt(c, r, y) or raw
    local eff = ir
    if sr and sr < raw then eff = eff - 1 end
    local m = n - 1
    if m < 0 then m = 0 end
    if eff < 1 then eff = 1 elseif eff > m + 1 then eff = m + 1 end
    return eff
end

-- Dashed outline around the source slot = dropping here keeps the card in place.
function showOwnHint(c, r, cardW, n)
    local col = noteAccentColor(n, C.accent)
    local margin, cw, gapX, header = metrics()
    local x = margin + fixedW() + (c - 1) * (cw + gapX)
    local y = header + (r - 1) * pitch
    setOpt('DropHint', 'Shape', 'Rectangle 0,0,' .. cardW .. ',' .. cardH .. ',' .. rnd(12 * scale)
        .. ' | Fill Color ' .. col .. ',14 | StrokeWidth 2 | Stroke Color ' .. col .. ',150 | StrokeDashes 2,2')
    setOpt('DropHint', 'Shape2', '')
    setOpt('DropHint', 'X', rnd(x)); setOpt('DropHint', 'Y', rnd(y))
    SKIN:Bang('!UpdateMeter', 'DropHint')
    show('DropHint')
end

function showInsertHint(c, ir, cardW, n, fallbackCol)
    local col = noteAccentColor(n, fallbackCol)
    local margin, cw, gapX, header, gapY = metrics()
    local x = margin + fixedW() + (c - 1) * (cw + gapX)
    local top = header + (ir - 1) * pitch
    local y = top - gapY / 2 - 1.5
    setOpt('DropHint', 'Shape', 'Rectangle 0,0,' .. cardW .. ',3,1.5 | Fill Color ' .. col .. ',240 | StrokeWidth 0')
    setOpt('DropHint', 'Shape2', 'Rectangle -4,-2,' .. (cardW + 8) .. ',7,3.5 | Fill Color ' .. col .. ',55 | StrokeWidth 0')
    setOpt('DropHint', 'X', rnd(x)); setOpt('DropHint', 'Y', rnd(y))
    SKIN:Bang('!UpdateMeter', 'DropHint')
    show('DropHint')
end

function moveNoteToDate(from, c, insRow, rawRow)
    local src = notes[from]
    if not src or not c then return end
    local d = colDate(c)
    local kind, sc, sr = sourceSlotOf(from)
    local effRow = tonumber(insRow) or 1
    if kind == 'date' and sc == c and rawRow and sr and sr < rawRow then
        effRow = effRow - 1
    end
    src.pin = nil
    src.date = d
    local t = table.remove(notes, from)
    count = #notes
    local same = {}
    for idx = 1, #notes do
        if notes[idx].date == d then same[#same + 1] = idx end
    end
    local pos
    if effRow >= 1 and effRow <= #same then pos = same[effRow]
    elseif #same == 0 then pos = #notes + 1
    else pos = same[#same] + 1 end
    table.insert(notes, pos, t)
    count = #notes
    sel = pos
end

function showDropHint(hx, hy, cardW, n, fallbackCol)
    local col = noteAccentColor(n, fallbackCol)
    setOpt('DropHint', 'Shape', 'Rectangle 0,0,' .. cardW .. ',' .. cardH .. ',' .. rnd(12 * scale)
        .. ' | Fill Color ' .. col .. ',30 | StrokeWidth 2 | Stroke Color ' .. col .. ',200')
    setOpt('DropHint', 'Shape2', '')
    setOpt('DropHint', 'X', hx); setOpt('DropHint', 'Y', hy)
    SKIN:Bang('!UpdateMeter', 'DropHint')
    show('DropHint')
end
function paintGhostCard(n, strokeOverride)
    local _, cardW = metrics()
    local th = THEMES[clamp(tonumber(n and n.theme) or 1, 1, 4)]
    local rr = rnd(12 * scale)
    local isAI = (n and n.src == 'ai')
    local fill = isAI and '26,58,74,210' or ((th and th.card) or '38,44,72,205')
    local stroke = strokeOverride or (noteAccentColor(n, C.accent) .. ',190')
    setOpt('GhostCard', 'Shape', 'Rectangle 0,0,' .. cardW .. ',' .. cardH .. ',' .. rr .. ' | Fill Color ' .. fill .. ' | StrokeWidth ' .. math.max(1, rnd(1.5 * scale)) .. ' | Stroke Color ' .. stroke)
    setOpt('GhostName', 'StringAlign', 'LeftTop')
    setOpt('GhostName', 'FontSize', rnd(8 * scale))
    setOpt('GhostName', 'FontColor', C.text .. ',250')
    setOpt('GhostName', 'Text', (n and n.name) or '')
    setOpt('GhostText', 'FontSize', rnd(10 * scale))
    setOpt('GhostText', 'FontColor', (th and th.head) or (C.text .. ',230'))
    setOpt('GhostText', 'W', math.max(20, cardW - rnd(28 * scale)))
    setOpt('GhostText', 'H', math.max(24, cardH - rnd(44 * scale)))
    setOpt('GhostText', 'Text', (n and n.text) or '')
end
local function showGhost(i)
    paintGhostCard(notes[i])
    setOpt('GhostCard', 'X', ghostX); setOpt('GhostCard', 'Y', ghostY)
    setOpt('GhostName', 'X', ghostX + rnd(14 * scale)); setOpt('GhostName', 'Y', ghostY + rnd(8 * scale))
    setOpt('GhostText', 'X', ghostX + rnd(14 * scale)); setOpt('GhostText', 'Y', ghostY + rnd(40 * scale))
    SKIN:Bang('!UpdateMeter', 'GhostCard'); SKIN:Bang('!UpdateMeter', 'GhostName'); SKIN:Bang('!UpdateMeter', 'GhostText')
    show('GhostCard'); show('GhostName'); show('GhostText')
end
local function hideGhost()
    hide('GhostCard'); hide('GhostName'); hide('GhostText')
    -- ƒ¨»œŒª÷√∑≈¥∞ø⁄Õ‚£∫»Œ∫Œ¬©Õ¯µƒ show “≤≤ªª·‘⁄¥ÌŒÛŒª÷√…¡“ªœ¬
    setOpt('GhostCard', 'X', -500); setOpt('GhostCard', 'Y', -500)
    setOpt('GhostName', 'X', -500); setOpt('GhostName', 'Y', -500)
    setOpt('GhostText', 'X', -500); setOpt('GhostText', 'Y', -500)
    setOpt('GhostCard', 'Shape', 'Rectangle 0,0,1,1 | Fill Color 0,0,0,1 | StrokeWidth 0')
    SKIN:Bang('!UpdateMeter', 'GhostCard'); SKIN:Bang('!UpdateMeter', 'GhostName'); SKIN:Bang('!UpdateMeter', 'GhostText')
    local m = SKIN:GetMeter('GhostCard')
    if m and tostring(m:GetOption('Hidden')) ~= '1' then
        -- SKIN:Bang('!Log', 'GhostCard still visible after drop', 'Warning')
    end
end


local function insertAt(date, row, note)
    local same = {}
    for i = 1, #notes do if notes[i].date == date then same[#same + 1] = i end end
    local pos
    if row >= 1 and row <= #same then pos = same[row]
    elseif #same == 0 then pos = #notes + 1
    else pos = same[#same] + 1 end
    table.insert(notes, pos, note)
    count = #notes
    normalize()
end

function beginNewDrag(mname, mx, my)
    if cardClicksLocked() then return end
    if FAVUI and FAVUI.drag then
        FAVUI.drag = nil
        hideGhost(); hide('DropHint'); newZoneReset()
    end
    if boardLocked() then return end
    if count >= MAXN then return end
    lastDragX, lastDragY = nil, nil
    gridRows = rows
    NEW_DRAG = true
    local m = SKIN:GetMeter(tostring(mname))
    local ax, ay = 0, 0
    if m then ax = m:GetX(true) or 0; ay = m:GetY(true) or 0 end
    downX, downY = ax + (tonumber(mx) or 0), ay + (tonumber(my) or 0)
    local _, cardW = metrics()
    newGrabDX, newGrabDY = rnd(80 * scale), rnd(13 * scale)
    pending = true
    ghostX, ghostY = downX - newGrabDX, downY - newGrabDY
    dragIdx = -1
end
function beginDrag(i, mname, mx, my)
    if cardClicksLocked() then return end
    i = tonumber(i) or 0
    if i < 1 or i > #notes then dragIdx = -1; return end
    hintFixed = false
    if boardLocked() then return end
    gridRows = rows
    -- ∑¿”˘£∫…œ“ª¥Œ ’≤ÿÕœ≥ˆ√ª◊ﬂÕÍæÕπÿ¡À√Ê∞Â£¨’‚¿Ôœ»«Â∏…æª
    if FAVUI and FAVUI.drag then
        FAVUI.drag = nil
        hideGhost(); hide('DropHint'); newZoneReset()
    end
    i = tonumber(i); mx = tonumber(mx) or 0; my = tonumber(my) or 0
    if not canEdit() then return end
    if not i or i < 1 or i > count then return end
    if editIdx == i then cancel() end
    local m = SKIN:GetMeter(tostring(mname))
    local ax, ay = 0, 0
    if m then ax = m:GetX(true) or 0; ay = m:GetY(true) or 0 end
    downX, downY = ax + mx, ay + my
    -- ◊•»°‘≠µ„±ÿ–Î”√ø®∆¨◊‘º∫µƒ∆¡ƒªŒª÷√£∫≥£◊§«¯ø®∆¨≤ª‘⁄ colLists ∏ÒŒª¿Ô£¨
    -- ”√ slotPos ª·∞—”ƒ¡Èø®’˚ÃÂ∆´“∆“ª∏ˆ∏ÒŒª
    local cardM = SKIN:GetMeter('Card' .. (i - 1))
    local x, y = 0, 0
    if cardM then x = cardM:GetX(true) or 0; y = cardM:GetY(true) or 0 end
    if x == 0 and y == 0 then
        local c, r = 1, 1
        for cc = 1, cols do
            for rr, idx in ipairs(colLists[cc] or {}) do
                if idx == i then c, r = cc, rr end
            end
        end
        x, y = slotPos(r, c)
    end
    -- ±ÍÃ‚¿∏£®∫¨”“…œΩ« °¡ ∞¥≈•£©≤ª≤Œ”ÎÕœ◊ß£∫µ„±ÍÃ‚ «ªª…´£¨µ„ °¡  «…æ≥˝°£
    -- my  «°∏¥•∑¢’‚¥Œ∞¥œ¬µƒƒ«∏ˆ Meter°πƒ⁄µƒ◊¯±Í£®Card / Text / Name ∂ºª·µ˜µΩ’‚¿Ô£©£¨
    -- ±ÿ–Îœ»ªªÀ„≥…œ‡∂‘ø®∆¨µƒ y£¨∑Ò‘Ú¥”’˝ŒƒªÚ±ÍÃ‚∞¥œ¬ ± my ª·¥” 0 ø™ º°¢±ªŒÛ≈–≥…±ÍÃ‚¿∏°£
    local relY = my
    local cardM0 = SKIN:GetMeter('Card' .. (i - 1))
    local srcM0 = SKIN:GetMeter(tostring(mname))
    if cardM0 and srcM0 and tostring(mname) ~= ('Card' .. (i - 1)) then
        relY = (srcM0:GetY(false) or 0) - (cardM0:GetY(false) or 0) + my
    end
    if relY < rnd(30 * scale) then
        dragIdx = -1
        return
    end
    lastDragX, lastDragY = nil, nil
    pressMX, pressMY = mx, my
    grabDX, grabDY = downX - x, downY - y
    dragIdx = i; dragTo = 1; sel = i; pending = true
    ghostX, ghostY = x, y
    -- ∆ÕœÀ≤º‰«ÂµÙ∆‰À¸ø®∆¨¡Ùœ¬µƒ—°÷–øÚ”Î…´∞Â
    if swMetersExist() then for k = 1, 4 do hide('Sw_' .. k) end end
    hide('SelRing')
    hoverIdx = -1
    refreshDel()
    setOpt('NewZoneText', 'Text', 'Õœ»Î ’≤ÿ')
    ring()
end


-- ===== Àı∑≈¥≈Œ¸ =====
local SNAP = { 0.6, 0.75, 1.0, 1.25, 1.5, 2.0, 2.5 }
local SNAP_STRONG = { [1.0] = true, [1.5] = true, [2.5] = true }
local snapHold = nil

local function snapRadius(target)
    return SNAP_STRONG[target] and 0.04 or 0.02
end

-- ∑µªÿ£®Œ¸∏Ω∫Ûµƒ÷µ,  «∑ÒŒ¸◊°ƒ≥∏ˆµµŒª£©
local function snapValue(v, maxS)
    if snapHold then
        -- Œ¸◊°∫Û“™”–ªÿ÷Õ£∫Õœ≥ˆ 1.8 ±∂∞Îæ∂≤≈Õ—π≥£¨±‹√‚¡ŸΩÁ∂∂∂Ø
        if math.abs(v - snapHold) <= snapRadius(snapHold) * 1.8 and snapHold <= maxS + 1e-6 then
            return snapHold, true
        end
        snapHold = nil
    end
    local best, bd = nil, 1e9
    for _, target in ipairs(SNAP) do
        if target <= maxS + 1e-6 then
            local d = math.abs(v - target)
            if d <= snapRadius(target) and d < bd then best, bd = target, d end
        end
    end
    if best then
        snapHold = best
        return best, true
    end
    return v, false
end

local HANDLE_FREE = 'Ellipse 8,8,8 | Fill Color 255,255,255,90 | StrokeWidth 1 | Stroke Color 255,255,255,170'
local HANDLE_SNAP = 'Ellipse 8,8,8 | Fill Color ' .. C.accent .. ',230 | StrokeWidth 1 | Stroke Color ' .. C.accent .. ',255'

local scaleTipKey = nil

-- ÊãñÂä®ÂÖ®Á®ãÊòæÁ§∫ÂΩìÂâçÁôæÂàÜÊØîÔºöÂõ∫ÂÆö 11 Âè∑Â≠óÔºà‰∏çÈöèÂÄçÁéáÊîæÂ§ßÔºâÔºåËÉ∂ÂõäÂ∫ïÊîæÂú®ÊâãÊüÑÊ≠£‰∏äÊñπÔºõ
-- Ë¥¥Âà∞Á™óÂè£Âè≥ËæπÊó∂ÂêëÂ∑¶Êî∂ÔºåÈÅøÂÖçÊóßÁâàÂú®Âè≥‰∏ãËßíË¢´Ë£ÅÊéâ„ÄÇ
function scaleTipShow(v, hit)
    local txt = string.format('%d%%', math.floor(v * 100 + 0.5))
    local key = txt .. (hit and 's' or 'n') .. '|' .. tostring(scale)
    if key == scaleTipKey then return end
    scaleTipKey = key

    local hm = SKIN:GetMeter('Handle')
    local hx, hy = 0, 0
    if hm then hx = hm:GetX(true) or 0; hy = hm:GetY(true) or 0 end
    local hr = rnd(8 * scale)
    local hcx, hcy = rnd(19 * scale), rnd(19 * scale)
    local w = tonumber(SKIN:GetVariable('SW')) or 0

    setOpt('ScaleTip', 'Text', txt)
    setOpt('ScaleTip', 'FontSize', 11)
    setOpt('ScaleTip', 'FontColor', hit and (C.accent .. ',255') or (C.text .. ',235'))
    SKIN:Bang('!UpdateMeter', 'ScaleTip')
    local tm = SKIN:GetMeter('ScaleTip')
    local tw = (tm and tm:GetW()) or 0
    local th = (tm and tm:GetH()) or 0
    local bw = math.max(46, rnd(tw) + 18)
    local bh = math.max(24, rnd(th) + 6)

    local cx = hx + hcx
    local bx = rnd(clamp(cx - bw / 2, 8, math.max(8, w - bw - 8)))
    local by = rnd(hy - bh - 8)
    if by < 6 then by = rnd(hy + hr * 2 + 8) end

    setOpt('ScaleTipBg', 'Shape', 'Rectangle 0,0,' .. bw .. ',' .. bh .. ',' .. rnd(bh / 2)
        .. ' | Fill Color 20,26,40,236 | StrokeWidth 1 | Stroke Color ' .. C.accent .. ',' .. (hit and 220 or 90))
    setOpt('ScaleTipBg', 'X', bx); setOpt('ScaleTipBg', 'Y', by)
    setOpt('ScaleTip', 'X', rnd(bx + bw / 2)); setOpt('ScaleTip', 'Y', rnd(by + bh / 2))
    SKIN:Bang('!UpdateMeter', 'ScaleTipBg')
    SKIN:Bang('!UpdateMeter', 'ScaleTip')
    show('ScaleTipBg'); show('ScaleTip')
    SKIN:Bang('!Redraw')
end

function scaleTipHide()
    scaleTipKey = nil
    hide('ScaleTipBg')
    hide('ScaleTip')
    snapHold = nil
end

function beginScale(mname, mx, my)
    scaling = true
    scaleStart = scale
    local m = SKIN:GetMeter(tostring(mname))
    local ax, ay = 0, 0
    if m then ax = m:GetX(true) or 0; ay = m:GetY(true) or 0 end
    scaleDownX, scaleDownY = ax + (tonumber(mx) or 0), ay + (tonumber(my) or 0)
    dragIdx = -1
    hide('DropHint')
    scaleTipShow(scale, false)   -- Êåâ‰∏ãÂ∞±ÊòæÁ§∫ÂΩìÂâçÂÄçÁéáÔºå‰∏çÁ≠âÂê∏ÈôÑ
end

function drag(x, y)
    x = tonumber(x); y = tonumber(y)
    if not x or not y then return end
    lastDragX, lastDragY = x, y
    if FAVUI and FAVUI.barDrag then
        favBarMove(y)
        return
    end
    if FAVUI and FAVUI.drag then
        dragFav(x, y)
        return
    end
    if NEW_DRAG then
        if pending then
            local ddx, ddy = x - downX, y - downY
            if math.sqrt(ddx * ddx + ddy * ddy) < 6 then return end
            pending = false
            setOpt('GhostCard', 'Shape', 'Rectangle 0,0,' .. rnd(160 * scale) .. ',' .. rnd(40 * scale) .. ',' .. rnd(6 * scale) .. ' | Fill Color 40,36,70,210 | StrokeWidth 1 | Stroke Color ' .. C.accentBlue .. ',170')
            setOpt('GhostName', 'Text', '–¬±„«©')
            hide('GhostText')
            show('GhostCard'); show('GhostName')


        end
        ghostX, ghostY = x - newGrabDX, y - newGrabDY
        setOpt('GhostCard', 'X', ghostX); setOpt('GhostCard', 'Y', ghostY)
        setOpt('GhostName', 'X', ghostX + rnd(80 * scale)); setOpt('GhostName', 'Y', ghostY + rnd(20 * scale)); setOpt('GhostName', 'StringAlign', 'CenterCenter'); setOpt('GhostName', 'FontSize', rnd(9 * scale))
        setOpt('GhostText', 'X', ghostX + rnd(14 * scale)); setOpt('GhostText', 'Y', ghostY + rnd(40 * scale))
        if fixedHit(x, y) then
            hintValid = true
            dragCol, dragRow = nil, nil
            local margin, cardW, gapX, header = metrics()
            local fr = fixedSlotAt(y)
            newFixedSlot = fr
            local fy = header + math.min(math.max(0, (rows or 1) - 1), math.max(0, fr - (FIXUI and FIXUI.scroll or 0) - 1)) * pitch
            showDropHint(margin, fy, cardW, nil, (THEMES[1] and THEMES[1].accent) or C.accent)
            SKIN:Bang('!Redraw')
            return
        end
        newFixed = false
        local c, r, ok = targetCellSmart(x, y)
        if not boardYOk(y) then ok = false; c, r = nil, nil end
        if ok and c and r then
            local _, cardW = metrics()
            local ir = insertRowAt(c, r, y)
            showInsertHint(c, ir, cardW, nil, (THEMES[1] and THEMES[1].accent) or C.accentBlue)
            hintValid = true
            dragCol = c
            dragRow = ir
        else
            hide('DropHint')
            hintValid = false
        end
        SKIN:Bang('!Redraw')
        return
    end
    if scaling then
        local maxS = maxScaleFor(rows)
        -- ÁÅµÊïèÂ∫¶Ôºö(dx+dy) ÊØè 1500px = 1.0 ÂÄç„ÄÇÊóßÂÄº 2000 Âú® 2560x1440 ‰∏ä‰ªé 1.0 ÊúÄÂ§öÂè™ËÉΩÊãñÂà∞Á∫¶ 2.40Ôºå
        -- Âà∞‰∏ç‰∫ÜÊñ∞ÁöÑ 2.5 ‰∏äÈôêÔºõ1500 Êó∂ 1.0->2.5 ÈúÄ 2250pxÔºåÂ±èÂπïÂÜÖÂèØËææÔºà0.6->2.5 ‰πüÂ§üÔºâ„ÄÇ
        local raw = clamp(scaleStart + ((x - scaleDownX) + (y - scaleDownY)) / 1500, SCALE_MIN, maxS)
        local ns, hit = snapValue(raw, maxS)
        if math.abs(ns - scale) > 0.004 then scale = ns; layout() end
        scaleTipShow(ns, hit)   -- ÂÖ®Á®ãÊòæÁ§∫ÔºöÊú™Âê∏ÈôÑÊó∂‰πüÊòæÁ§∫ÂΩìÂâçÁôæÂàÜÊØî
        return
    end
    if dragIdx < 1 then return end
    if pending then
        local dx, dy = x - downX, y - downY
        if math.sqrt(dx * dx + dy * dy) < 6 then return end
        pending = false
        hoverIdx = -1; refreshDel(); hide('SelRing')
        hideCard(dragIdx)
        showGhost(dragIdx)
    end
    ghostFollowXY(x, y)
    if fixedHit(x, y) then
        hintFixed = true
        hintValid = true
        dragCol = nil
        dragTo = nil
        dragRawRow = nil
        local margin, cardW, gapX, header = metrics()
        local fr = fixedSlotAt(y)
        hintFixedSlot = fr
        local fy = header + math.min(math.max(0, (rows or 1) - 1), math.max(0, fr - (FIXUI and FIXUI.scroll or 0) - 1)) * pitch
        showDropHint(margin, fy, cardW, notes[dragIdx], C.accent)
        SKIN:Bang('!Redraw')
        return
    end
    hintFixed = false
    local c, r, ok = targetCellSmart(x, y)
    if ok and c and r then
        dragRawRow = r
        local _, cardW = metrics()
        local f = moveLandingRow(dragIdx, c, r, y)
        local kind, sc, sr = sourceSlotOf(dragIdx)
        if kind == 'date' and sc == c and sr == f then
            -- final position equals its current slot: dashed "stays here" outline
            dragCol = nil; dragTo = nil
            showOwnHint(c, f, cardW, notes[dragIdx])
            hintValid = false
        else
            local ir = insertRowAt(c, r, y)
            showInsertHint(c, f, cardW, notes[dragIdx])
            dragCol = c
            dragTo = ir
            hintValid = true
        end
    else
        hide('DropHint')
        hintValid = false
    end
    ghostFollowXY(x, y)
    SKIN:Bang('!Redraw')
end

-- ”ƒ¡Èø®∏˙ÀÊ Û±Í£∫À˘”–Õœ◊ß∑÷÷ßπ≤”√£¨±£÷§ø®”ÎŒƒ◊÷”¿‘∂Õ¨≤Ω
function ghostFollowXY(x, y, gdx, gdy)
    local margin, cardW, gapX, header, gapY, bottom, ch = metrics()
    local boardW = margin * 2 + fixedW() + cols * cardW + (cols - 1) * gapX
    local gx = clamp(x - (gdx or grabDX), 4, boardW - cardW - 4)
    local gy = clamp(y - (gdy or grabDY), 4, header + rows * pitch - gapY - 4)
    if gx ~= ghostX or gy ~= ghostY then
        ghostX, ghostY = gx, gy
        setOpt('GhostCard', 'X', gx); setOpt('GhostCard', 'Y', gy)
        setOpt('GhostName', 'X', gx + rnd(14 * scale)); setOpt('GhostName', 'Y', gy + rnd(8 * scale))
        setOpt('GhostText', 'X', gx + rnd(14 * scale)); setOpt('GhostText', 'Y', gy + rnd(40 * scale))
    end
end

-- ===== ∑¨æÁ±„«© =====
ANIME = { waiting = false, lastRun = 0, imported = '' }

function resPath(f) return SKIN:GetVariable('CURRENTPATH') .. '@Resources\\' .. f end

function readFileRaw(fp)
    local f = io.open(fp, 'rb')
    if not f then return nil end
    local d = f:read('*a'); f:close(); return d
end





-- ===== »»º¸øÏº« =====



-- ===== Ã˘Õº¡–±Ì£®◊‘∂Ø∑¢œ÷£©=====



-- ===== Ã˘Õº—°‘Ò√Ê∞Â£®øÁ≈‰÷√£©=====

IMG_OK = {}

function cycleImg()
    local idx = (hoverIdx and hoverIdx >= 0) and (hoverIdx + 1) or sel
    if not idx or idx < 1 or not notes[idx] then
        SKIN:Bang('!Log', 'œ»–¸Õ£ªÚ—°÷–“ª’≈±„«©', 'Notice'); return
    end
    local cur = notes[idx].img
    local nxt = IMG_LIST[1]
    if cur then
        for k = 1, #IMG_LIST do
            if IMG_LIST[k] == cur then
                nxt = IMG_LIST[k + 1]
                break
            end
        end
    end
    notes[idx].img = nxt
    writeAll()
    layout()
    SKIN:Bang('!Log', 'Ω«±Í -> ' .. tostring(nxt), 'Notice')
end

function drop(mx, my)
    count = #notes
    local hadFixed = hintFixed
    hintFixed = false
    if FAVUI and FAVUI.barDrag then
        favBarEnd()
        return
    end
    if FAVUI and FAVUI.drag then
        favDrop(mx, my)
        return
    end
    -- ∂µµ◊£∫»Œ∫Œ“ª¥ŒÀ… ÷∂º∞—–¬Ω®«¯Œƒ◊÷∏¥‘≠
    if not (dragIdx and dragIdx >= 1) then setOpt('NewZoneText', 'Text', 'Õœ≥ˆ–¬±„«©') end
    -- Press is only a drag after drag() passes the 6px threshold and clears pending.
    -- Text/Name/MeasureMouse call drop() without coords, so the old pressMX/my guard could not catch them:
    -- tiny jitter left lastDragX/Y set and went into fixedHit() with a stale hintFixedSlot (default 1),
    -- which swapped a lower pinned card with the first one on alternating clicks.
    if dragIdx and dragIdx >= 1 and pending then
        dragIdx = -1; pending = false; dragCol = nil; dragTo = nil; dragRow = nil; dragRawRow = nil
        hintFixed = false; hintValid = false
        lastDragX, lastDragY = nil, nil
        hideGhost(); hide('DropHint')
        return
    end
    -- µ„‘⁄ø®∆¨±ÍÃ‚Ãı”“≤‡µƒÀƒ∏ˆ…´µ„…œ£∫«–ªª≈‰…´£¨≤ªΩ¯Õœ◊ß¬ﬂº≠
    mx, my = tonumber(mx), tonumber(my)
    -- æªŒª“∆≤ªµΩ 8px  ”Œ™µ„ª˜£∫‘≠¬∑∑µªÿ£¨≤ª≤Œ”Î»Œ∫ŒªªŒª≈–∂®°£
    -- ÷Æ«∞µ„±ÍÃ‚ª·ªªŒª£¨ «“ÚŒ™ MouseDown ¥©Õ∏µΩ Card ∆¡ÀÕœ◊ß£¨
    -- À… ÷ ± fixedSlotAt() ∞—¬‰µ„À„≥…œ‡¡⁄∏Ò£¨insertPinnedAt æÕ∞—À¸≤ÂµΩ¡À…œ“ª’≈«∞√Ê°£
    if pressMX and pressMY and mx and my
        and math.abs(mx - pressMX) < 8 and math.abs(my - pressMY) < 8 then
        dragIdx = -1; pending = false; hintFixed = false; hintValid = false
        hideGhost(); hide('DropHint')
        setOpt('NewZoneText', 'Text', 'Õœ≥ˆ–¬±„«©')
        return
    end
    -- $  «√◊Ãÿœ‡∂‘◊¯±Í£ªÕœ◊ß¬‰µ„±ÿ–Î”√∆¡ƒª◊¯±Í£¨∑Ò‘Ú≥£◊§«¯/ ’≤ÿ«¯≈–∂®ª·¥ÌŒª
    if dragIdx and dragIdx >= 1 and lastDragX and lastDragY then
        mx, my = lastDragX, lastDragY
    end
    -- ÕœµΩ°∏Õœ≥ˆ–¬±„«©°πøÚ =  ’Ω¯ ’≤ÿø‚
    local cx, cy = mx, my
    if (not cx or not cy) then cx, cy = lastDragX, lastDragY end
    if cx and cy and dragIdx and dragIdx >= 1 and lastZone then
        local z = lastZone
        if cx >= z.x and cx <= z.x + z.w and cy >= z.y and cy <= z.y + z.h then
            -- πÿº¸£∫œ»«ÂµÙÕœ◊ß◊¥Ã¨£¨∑Ò‘Ú favAdd ¿Ôµƒ layout() ª·∞—°∏Õœ◊ß÷–µƒƒ«’≈°πÃ¯π˝∏¸–¬£¨
            -- µº÷¬À˜“˝“∆Œª∫Ûµƒƒ≥’≈ø®∆¨Õ£‘⁄“˛≤ÿ◊¥Ã¨£¨÷±µΩœ¬“ª¥Œ layout ≤≈ª÷∏¥
            local dragI = dragIdx
            dragIdx = -1
            pending = false
            favAdd(dragI)
            hideGhost(); hide('DropHint')
            setOpt('NewZoneText', 'Text', 'Õœ≥ˆ–¬±„«©')
            dragIdx = -1; pending = false
            return
        end
    end

    -- ÕœΩ¯≥£◊§«¯£∫Ã·«∞¿πœ¬£¨±‹√‚¬‰Ω¯œ¬√Êµƒ…´∞Â/ ±º‰¡–¬ﬂº≠
    if mx and my and dragIdx and dragIdx >= 1 and fixedHit(mx, my) then
        local moved = table.remove(notes, dragIdx)
        count = #notes
        if moved then
            insertPinnedAt(hintFixedSlot or 1, moved)
        end
        sel = nil
        dragIdx = -1; pending = false; dragCol = nil; dragTo = nil
        hide('DropHint'); hideGhost()
        setOpt('NewZoneText', 'Text', 'Õœ≥ˆ–¬±„«©')
        writeAll(); layout()
        SKIN:Bang('!UpdateMeter', '*')
        SKIN:Bang('!Redraw')
        return
    end

    if mx and my and dragIdx and dragIdx >= 1 then
        local m = dragIdx - 1
        for k = 1, 4 do
            local sw = SKIN:GetMeter('Sw' .. m .. '_' .. k)
            if sw then
                local sx, sy = sw:GetX(), sw:GetY()
                if sx and sy and mx >= sx - 3 and mx <= sx + 13 and my >= sy - 3 and my <= sy + 15 then
                    dragIdx = -1; pending = false
                    hide('DropHint'); hideGhost()
                    setOpt('NewZoneText', 'Text', 'Õœ≥ˆ–¬±„«©')
                    setTheme(k)
                    return
                end
            end
        end
    end

    if NEW_DRAG then
        NEW_DRAG = false
        hide('DropHint')
        hideGhost()
        if newFixed then
            newFixed = false
            hintValid = false
            pending = false
            dragCol, dragRow = nil, nil
            insertPinnedAt(newFixedSlot or 1, { date = todayStr(), name = defaultName(), text = '–¬±„«©', src = 'user' })
            writeAll(); layout()
            return
        end
        local c, r, ok = dragCol, dragRow, hintValid
        hintValid = false
        pending = false
        dragCol = nil
        dragRow = nil
        if ok and c and r then
            local d = colDate(c)
            insertAt(d, r, { date = d, name = defaultName(), text = '–¬±„«©', src = 'user' })
            sel = -1
            writeAll()
        end
        layout()
        -- –¬»’∆⁄¡–≥ˆœ÷∫Û£¨∞¥≈‰÷√“≥πÊ‘Ú≤π∆Î◊‘∂Ø±„«©
        if ok then autoGen(); layout() end
        return
    end
    if scaling then
        scaling = false
        scaleTipHide()
        writeAll(); layout()
        return
    end
    if dragIdx < 1 then pending = false; return end
    local wasDragging = not pending
    local from = dragIdx
    -- snapshot old dates by reference (index shifts are safe)
    local snap = {}
    for i = 1, count do snap[i] = { note = notes[i], date = notes[i].date } end
    hide('DropHint')
    if wasDragging and hadFixed then
        local moved = table.remove(notes, from)
        count = #notes
        if moved then insertPinnedAt(hintFixedSlot or 1, moved) end
        sel = nil
        hintFixed = false
        writeAll()
    elseif wasDragging and hintValid and dragCol and dragCol >= 1 and dragTo and dragRawRow then
        -- unified move: drop before/after the target card by upper/lower half (no swap)
        if sourceIsTargetSlot(from, dragCol, dragRawRow, nil) then
            -- originally on its own slot: no-op
        else
            moveNoteToDate(from, dragCol, dragTo, dragRawRow)
            writeAll()
        end
    end
    -- an auto note dragged off its date counts as deleting it: suppress that date
    for _, s in ipairs(snap) do
        if s.note and s.note.src == 'auto' and s.note.date ~= s.date then
            local nm = s.note.name
            if nm and nm ~= '' then autoskips[s.date .. '|' .. nm] = true
            else autoskips[s.date] = true end
        end
    end
    hideGhost()
    setOpt('NewZoneText', 'Text', 'Õœ≥ˆ–¬±„«©')
    dragIdx = -1; pending = false; dragCol = nil; dragRawRow = nil; hintFixed = false
    writeAll()
    layout()
    -- Õœ∂Ø“—”–±„«©µΩ–¬»’∆⁄∫Û£¨Õ¨—˘Œ™–¬»’∆⁄≤π∆Î◊‘∂Ø±„«©
    autoGen()
    layout()
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

-- ===== ±‡º≠ =====
function focusBox()
    SKIN:Bang('!UpdateMeter', 'EditBox')
    -- TextEdit ignores InitialText changes after its first focus; Reset re-reads it (fixes stale title/body on re-open)
    SKIN:Bang('!TextEdit:Reset', 'EditBox')
    SKIN:Bang('!TextEdit:Focus', 'EditBox')
    SKIN:Bang('!TextEdit:SelectAll', 'EditBox')
    SKIN:Bang('!Redraw')
end
local function openBox(x, y, w, h, text, fs, fw, multiline, theme)
    setOpt('EditBox', 'X', x); setOpt('EditBox', 'Y', y)
    setOpt('EditBox', 'W', w); setOpt('EditBox', 'H', h)
    setOpt('EditBox', 'FontSize', fs or rnd(10 * scale))
    setOpt('EditBox', 'FontWeight', fw or 400)
    setOpt('EditBox', 'StringStyle', (fw and fw >= 600) and 'Bold' or 'Normal')
    setOpt('EditBox', 'Multiline', multiline and '1' or '0')
    setOpt('EditBox', 'SubmitOnEnter', '1')
    setOpt('EditBox', 'ClipString', multiline and '2' or '0')
    if theme then
        local cr, cg, cb = tostring(theme.card):match('(%d+),%s*(%d+),%s*(%d+)')
        local ar, ag, ab = tostring(theme.accent):match('(%d+),%s*(%d+),%s*(%d+)')
        cr, cg, cb = tonumber(cr) or 28, tonumber(cg) or 30, tonumber(cb) or 40
        ar, ag, ab = tonumber(ar) or 255, tonumber(ag) or 255, tonumber(ab) or 255
        local k = 0.16
        local rr = math.floor(cr + (ar - cr) * k + 0.5)
        local gg = math.floor(cg + (ag - cg) * k + 0.5)
        local bb = math.floor(cb + (ab - cb) * k + 0.5)
        setOpt('EditBox', 'SolidColor', rr .. ',' .. gg .. ',' .. bb .. ',246')
        setOpt('EditBox', 'FocusBorderColor', theme.accent .. ',210')
        setOpt('EditBox', 'FocusBorderWidth', 1)
        setOpt('EditBox', 'CaretColor', theme.accent .. ',255')
        setOpt('EditBox', 'SelectionColor', theme.accent .. ',130')
        setOpt('EditBox', 'FontColor', theme.head or (C.text .. ',255'))
    else
        setOpt('EditBox', 'SolidColor', '40,36,70,235')
        setOpt('EditBox', 'FocusBorderColor', C.accent .. ',200')
        setOpt('EditBox', 'FocusBorderWidth', 1)
        setOpt('EditBox', 'CaretColor', C.white .. ',255')
        setOpt('EditBox', 'SelectionColor', C.accent .. ',120')
        setOpt('EditBox', 'FontColor', C.text .. ',255')
    end
    setOpt('EditBox', 'InitialText', text)
    show('EditBox')
    SKIN:Bang('!UpdateMeter', 'EditBox')
    SKIN:Bang('!Redraw')
    SKIN:Bang('!CommandMeasure', 'FocusTimer', 'Execute 1')
end
-- ±„«©‘⁄∆¡ƒª…œµƒ◊Û…œΩ«£∫πÃ∂®±„«©”√≥£◊§«¯≤€Œª£¨∆‰À¸”√ ±º‰¡–∏ÒŒª
local locate

cardXY = function(i)
    local n = notes[i]
    if not n then return nil end
    local margin, cardW, gapX, header = metrics()
    if n.pin then
        local k = 0
        for idx = 1, count do
            if notes[idx].pin then
                k = k + 1
                if idx == i then break end
            end
        end
        local slot = k - FIXUI.scroll
        if slot < 1 or slot > rows then return nil end
        return margin, header + (slot - 1) * pitch
    end
    local c, r = locate(i)
    return slotPos(r, c)
end

locate = function(i)
    for cc = 1, cols do
        for rr, idx in ipairs(colLists[cc] or {}) do
            if idx == i then return cc, rr end
        end
    end
    return 1, 1
end

function edit(i)
    if cardClicksLocked() then return end
    i = tonumber(i) or sel
    if not canEdit() then return end
    if i < 1 or i > count then return end
    sel = i; editIdx = i; editMode = 0
    local margin, cardW, gapX, header = metrics()
    local x, y = cardXY(i)
    if not x then return end
    local th = THEMES[clamp(tonumber(notes[i].theme) or 1, 1, 4)]
    local isAI = notes[i].src == 'ai'
    local inTheme = { card = isAI and '26,58,74' or th.card, accent = isAI and C.accentBlue or th.accent, head = th.head }
    hide('Text' .. (i - 1))
    -- roomy multiline editor covering the body area instead of a 24px one-line strip
    local eh = math.max(rnd(48 * scale), cardH - rnd(52 * scale))
    openBox(x + rnd(10 * scale), y + rnd(36 * scale), cardW - rnd(22 * scale), eh, notes[i].text, rnd(10 * scale), nil, true, inTheme)
    ring()
end

function rename(i)
    if cardClicksLocked() then return end
    i = tonumber(i) or sel
    if not canEdit() then return end
    if i < 1 or i > count then return end
    if editIdx == i then cancel() end
    sel = i; editIdx = i; editMode = 1
    local margin, cardW, gapX, header = metrics()
    local x, y = cardXY(i)
    if not x then return end
    local nmMeter = SKIN:GetMeter('Name' .. (i - 1))
    local tw = 0
    if nmMeter then
        local ok, val = pcall(function() return nmMeter:GetW() end)
        if ok then tw = tonumber(val) or 0 end
    end
    local maxW = math.max(60, cardW - rnd(33 * scale) - rnd(30 * scale))
    local bw = math.min(maxW, math.max(rnd(80 * scale), tw + rnd(24 * scale)))
    local th = THEMES[clamp(tonumber(notes[i].theme) or 1, 1, 4)]
    local isAI = notes[i].src == 'ai'
    local inTheme = { card = isAI and '26,58,74' or th.card, accent = isAI and C.accentBlue or th.accent, head = th.head }
    hide('Name' .. (i - 1))
    -- aligned with the current title: Name X = x+33s, glyph top ~ y+18s; TextEdit adds ~5/3 px inner padding
    openBox(x + rnd(33 * scale), y + rnd(15 * scale), bw, rnd(22 * scale), notes[i].name, rnd(11 * scale), 600, false, inTheme)
    ring()
end

function commit(v)
    hide('EditBox')
    local i, mode = editIdx, editMode
    editIdx = -1; editMode = 0
    if mode == 2 then
        local nm = cleanName(v)
        if nm ~= '' then SKIN:Bang('!CommandMeasure', 'WeatherLua', "lookup('" .. nm .. "')") end
        layout(); if hoverIdx and hoverIdx >= 0 then ring() end; return
    end
    if i < 1 or i > count then layout(); return end
    if mode == 1 then
        local n = cleanName(v)
        if n == '' then n = defaultName() end
        notes[i].name = n
    else
        notes[i].text = clean(v)
        if notes[i].text == '' then notes[i].text = '(ø’)' end
    end
    if notes[i].src == 'auto' then notes[i].locked = true end
    writeAll(); layout()
    if hoverIdx and hoverIdx >= 0 then ring() end
end

-- EditBox OnSubmitAction stores [$Input] in a variable first; this lets multiline text pass safely
function commitInput()
    local v = SKIN:GetVariable('EditInput', '') or ''
    commit(v)
end

function cancel()
    hide('EditBox')
    editIdx = -1; editMode = 0
    layout()
end

function menuCopy() if sel >= 1 then copy(sel) end end
function menuTop() if sel >= 1 then top(sel) end end
function menuRaise() if sel >= 1 then raise(sel) end end
function menuLower() if sel >= 1 then lower(sel) end end
function menuDel() if sel >= 1 then del(sel) end end
function menuEdit() if sel >= 1 then edit(sel) end end
function menuRename() if sel >= 1 then rename(sel) end end

-- ===== »’∆⁄ / AI / ÃÏ∆¯ =====
-- Single rollover gate: compare the stored date with today. Only a forward date change
-- runs layout() then autoGen(); a one-day step is the normal midnight rollover, and
-- larger steps (sleep/hibernate) still catch up. A backward clock change only relabels.
function ensureToday()
    if not booted then return false end
    local d = todayStr()
    if d == toloday then return false end
    local diff = dateDiff(toloday, d)
    toloday = d
    if diff > 0 then
        log('day rollover ' .. tostring(diff) .. ' day(s): ' .. d)
        layout()
        autoGen()
    elseif diff < 0 then
        log('clock moved backward ' .. tostring(diff) .. ' day(s): ' .. d .. ' (no autoGen)')
        layout()
    end
    return true
end

function dateTick()
    ensureToday()
end

local function readAI()
    local d = readFile(AIIN)
    if not d then d = readFile(AI_ALT) end
    return d
end

function aiTick()
    local d = readAI()
    if not d or d == '' then return end
    ensureToday()
    count = #notes
    local n, upd = 0, 0
    local cut = dateAdd(todayStr(), -4)
    for line in (d .. '\n'):gmatch('([^\r\n]*)\r?\n') do
        if line ~= '' and line:sub(1, 1) ~= '#' then
            local ds, nm, tx = line:match('^(%d%d%d%d%-%d%d%-%d%d)\t([^\t]*)\t(.*)$')
            if ds and tx and ds >= cut and ds <= dateAdd(todayStr(), 1) then
                local target = (nm ~= '' and nm) or defaultName()
                -- Õ¨√˚Õ¨»’ ”Œ™Õ¨“ªÃı£∫∏¸–¬’˝Œƒ£¨≤ª–¬‘ˆ
                local hit = false
                for i = 1, #notes do
                    local nn = notes[i]
                    if nn and nn.date == ds and nn.name == target then
                        nn.text = tx
                        hit = true
                        upd = upd + 1
                        break
                    end
                end
                if not hit and count < MAXN then
                    count = count + 1
                    notes[count] = { date = ds, name = target, text = tx, src = 'ai' }
                    n = n + 1
                end
            end
        end
    end
    -- «Âø’Œƒº˛
    local f = io.open(AIIN, 'wb')
    if not f then f = io.open(AI_ALT, 'wb') end
    if f then f:write(''); f:close() end
    if n > 0 or upd > 0 then
        log('µº»Î AI ±„«© ' .. n .. ' Ãı£¨∏¸–¬ ' .. upd .. ' Ãı')
        writeAll()
        layout()
    end
end

function relayoutWeather()
    ensureToday()
    layout()
end
local AUTO_FILE, AUTO_ALT
local function autoPaths()
    local d = resDir()
    AUTO_FILE = d .. 'autonote.txt'
    AUTO_ALT = d .. 'autonote_alt.txt'
end
pcall(autoPaths)
local autoRules, autoCycle, autoBase = nil, 2, '2026-01-01'
local autoMode, autoInterval, autoTName, autoTText = 'cycle', 7, 'Ωª÷‹±®', ''
local autoDDay, autoDName, autoDText = 1, '‘¬±®', 'ª„◊‹±æ‘¬«Èøˆ'

function loadAuto()
    if not AUTO_FILE then pcall(autoPaths) end
    if autoRules then return end
    autoRules = {}
    autoCycle = 2
    autoBase = '2026-01-01'
    local data = readFile(AUTO_FILE) or readFile(AUTO_ALT)
    if data then
        for line in tostring(data):gmatch('[^\r\n]+') do
            local c = line:match('^#cycle%s+(%d+)')
            local b = line:match('^#base%s+(%d%d%d%d%-%d%d%-%d%d)')
            local mds = line:match('^#modes%s*([%a,]*)')
            if mds then
                autoModes = {}
                for one in mds:gmatch('[^,]+') do autoModes[#autoModes + 1] = one end
            end
            local md = line:match('^#mode%s+(%a+)')
            local iv = line:match('^#interval%s+(%d+)')
            local tn = line:match('^#tname%s+(.+)$')
            local tx = line:match('^#ttext%s+(.+)$')
            if md then autoMode = md end
            local dd = line:match('^#dday%s+(%d+)')
            local dn = line:match('^#dname%s+(.+)$')
            local dt = line:match('^#dtext%s+(.+)$')
            if dd then autoDDay = math.max(1, math.min(31, tonumber(dd))) end
            if dn then autoDName = dn end
            if dt then autoDText = dt end
            if iv then autoInterval = math.max(1, tonumber(iv)) end
            if tn then autoTName = tn end
            if tx then autoTText = tx end
            if c then autoCycle = math.max(1, math.min(7, tonumber(c))) end
            if b then autoBase = b end
            local idx, nm, tx = line:match('^(%d+)\t([^\t]*)\t(.*)$')
            if idx then autoRules[tonumber(idx)] = { name = nm, text = tx } end
        end
    end
    if not autoModes then
        autoModes = { autoMode or 'cycle' }
    end
    if not autoRules[1] then
        autoRules = { { name = '∂©ªı', text = '∂©ªı£∫»∑»œœ¬µ• ˝¡ø' }, { name = 'µΩªı', text = 'µΩªı£∫∫À∂‘µΩªı«Âµ•' } }
    end
end

function reloadAuto()
    autoRules = nil
    loadAuto()
    autoGen()
end

-- ===== ◊‘∂Ø±„«©≈‰÷√Ω”ø⁄£®≈‰÷√“≥ / agent π≤”√£© =====
local AUTO_KEYS = { modes=1, mode=1, cycle=1, base=1, interval=1,
                    tname=1, ttext=1, dday=1, dname=1, dtext=1 }

local function autoFile()
    if not AUTO_FILE then pcall(autoPaths) end
    return AUTO_FILE or AUTO_ALT
end

local function autoRaw()
    local f = autoFile()
    if not f then return '' end
    return readFile(f) or ''
end

function autoDump()
    local out = {}
    for line in tostring(autoRaw()):gmatch('[^\r\n]+') do
        if line:match('%S') then out[#out + 1] = line end
    end
    return table.concat(out, ' | ')
end

-- spec –Œ»Á "modes=monthly;interval=7"£¨value ¡Ùø’±Ì æ…æµÙ∏√º¸
function autoWrite(spec)
    local f = autoFile()
    if not f then return 'no-file' end
    local kv = {}
    for pair in tostring(spec or ''):gmatch('[^;]+') do
        local k, v = pair:match('^%s*([%w_]+)%s*=%s*(.-)%s*$')
        if k and AUTO_KEYS[k] then kv[k] = v end
    end
    if not next(kv) then return 'no-valid-key' end

    local old = autoRaw()
    if old ~= '' then
        local b = io.open(f .. '.bak', 'wb')
        if b then b:write(old); b:close() end
    end

    local lines, rules = {}, {}
    for line in tostring(old):gmatch('[^\r\n]+') do
        local k = line:match('^#([%w_]+)')
        if k and AUTO_KEYS[k] then
            if kv[k] ~= nil then
                if kv[k] ~= '' then lines[#lines + 1] = '#' .. k .. ' ' .. kv[k] end
                kv[k] = nil
            else
                lines[#lines + 1] = line
            end
        elseif line:match('%S') then
            rules[#rules + 1] = line
        end
    end
    for k, v in pairs(kv) do
        if v ~= '' then lines[#lines + 1] = '#' .. k .. ' ' .. v end
    end

    local out = table.concat(lines, '\r\n')
    if #rules > 0 then out = out .. '\r\n' .. table.concat(rules, '\r\n') end
    out = out .. '\r\n'

    local h = io.open(f, 'wb')
    if not h then return 'write-failed' end
    h:write(out)
    h:close()

    autoRules = nil
    loadAuto()
    autoGen()
    layout()
    return 'ok'
end

function autoGen()
    if not booted then return end
    local dates = {}
    for c = 1, cols do dates[#dates + 1] = colDate(c) end

    loadAuto()
    if not autoModes or #autoModes == 0 then return end
    local added = 0
    for _, d in ipairs(dates) do
        if not autoskips[d] then
            local dc0 = dateDiff(autoBase, d)
            local day = tonumber(d:sub(9, 10)) or 1
            local cands = {}

            for _, m in ipairs(autoModes) do
                local name, text
                if m == 'interval' then
                    if ((dc0 % autoInterval) + autoInterval) % autoInterval == 0 then
                        name, text = autoTName, autoTText
                    end
                elseif m == 'date' then
                    if day == autoDDay then name, text = autoDName, autoDText end
                elseif m == 'monthly' then
                    local ridx = ((day - 1) % autoCycle) + 1
                    local rule = autoRules[ridx] or autoRules[1]
                    name, text = rule.name, rule.text
                else
                    local ridx = ((dc0 % autoCycle) + autoCycle) % autoCycle + 1
                    local rule = autoRules[ridx] or autoRules[1]
                    name, text = rule.name, rule.text
                end
                if name and name ~= '' and not autoskips[d .. '|' .. name] then
                    local dup = false
                    for _, c2 in ipairs(cands) do if c2.name == name then dup = true end end
                    for i2 = 1, count do
                        if notes[i2].date == d and notes[i2].name == name then dup = true end
                    end
                    if not dup then cands[#cands + 1] = { name = name, text = text } end
                end
            end

            for _, c2 in ipairs(cands) do
                if count < MAXN then
                    count = count + 1
                    notes[count] = { date = d, name = c2.name, text = c2.text, src = 'auto' }
                    added = added + 1
                end
            end
        end
    end
    if added > 0 then
        -- Õ¨“ª»’∆⁄¿Ô»√◊‘∂Ø±„«©≈≈‘⁄”√ªß±„«©÷Æ«∞£®÷√∂•£©
        for a = 2, count do
            local k = notes[a]
            local b = a - 1
            while b >= 1 do
                local prev = notes[b]
                local swap = false
                if (prev.date or '') > (k.date or '') then
                    swap = true
                elseif (prev.date or '') == (k.date or '')
                    and prev.src ~= 'auto' and k.src == 'auto' then
                    swap = true
                end
                if not swap then break end
                notes[b + 1] = prev
                b = b - 1
            end
            notes[b + 1] = k
        end
        writeAll()
        layout()
        log('◊‘∂Ø…˙≥…÷˜Ã‚±„«© ' .. added .. ' Ãı')
    end
end

function clearAllSkips()
    -- ≈‰÷√±‰∏¸∫Û£∫«Â“÷÷∆ + «ÂµÙæ…µƒ◊‘∂Ø±„«©£¨»√À¸√«∞¥–¬πÊ‘Ú÷ÿ…˙≥…
    autoskips = {}
    -- œ»∞—«Â“÷÷∆µƒΩ·π˚¬‰≈Ã£∫¥ÀøÃ≤ª…æ±„«©£¨Ãı ˝≤ª±‰£¨≤ªª·¥•∑¢æ‹–¥±£ª§
    writeAll()
    local keep, lockedN = {}, 0
    for i = 1, count do
        local n = notes[i]
        if n.src ~= 'auto' then
            keep[#keep + 1] = n
        elseif n.locked then
            keep[#keep + 1] = n
            lockedN = lockedN + 1
        end
    end
    notes = keep
    count = #notes
    sel = -1
    editIdx = -1
    -- …æµÙæ…◊‘∂Ø±„«©ª·»√◊‹ ˝œ¬Ωµ£¨’‚¿Ô‘ –Ì“ª¥Œ£®ÀÊ∫Û autoGen ª·≤π∆Îµ±ÃÏ/¥Œ»’£©
    writeAll(true)
    autoGen()
    layout()
    if lockedN > 0 then
        SKIN:Bang('!Log', '”– ' .. lockedN .. ' Ãı“—À¯∂®µƒ◊‘∂Ø±„«©£¨±æ¥ŒŒ¥∏¸–¬', 'Notice')
    end
end

function editCity()
    editMode = 2
    editIdx = -1
    openBox(rnd(28 * scale), rnd(34 * scale), rnd(200 * scale), rnd(22 * scale), SKIN:GetVariable('city') or '')
end

function menuCity() editCity() end
-- «Â≥˝µ±«∞ø…º˚»’∆⁄µƒ°∏≤ª‘Ÿ◊‘∂Ø…˙≥…°π±Íº«£¨≤¢¡¢º¥≤π∆Î
function clearSkip()
    for c = 1, cols do
        local d = colDate(c)
        autoskips[d] = nil
        for k in pairs(autoskips) do
            if k:sub(1, #d + 1) == d .. '|' then autoskips[k] = nil end
        end
    end
    writeAll()
    autoGen()
    layout()
    SKIN:Bang('!Log', 'clearSkip: “—ª÷∏¥ø…º˚»’∆⁄µƒ◊‘∂Ø±„«©', 'Notice')
end

-- ===== ◊‘∂Ø±„«©“÷÷∆√Ê∞Â£®¡–Õ∑µ„ª˜£© =====
SKIPUI = { open = false, col = 0 }

function rulesForDate(d)
    loadAuto()
    local out = {}
    if not autoModes then return out end
    local dc0 = dateDiff(autoBase, d)
    local day = tonumber(d:sub(9, 10)) or 1
    for _, m in ipairs(autoModes) do
        local name, text
        if m == 'interval' then
            if ((dc0 % autoInterval) + autoInterval) % autoInterval == 0 then
                name, text = autoTName, autoTText
            end
        elseif m == 'date' then
            if day == autoDDay then name, text = autoDName, autoDText end
        elseif m == 'monthly' then
            local ridx = ((day - 1) % autoCycle) + 1
            local rule = autoRules[ridx] or autoRules[1]
            name, text = rule.name, rule.text
        else
            local ridx = ((dc0 % autoCycle) + autoCycle) % autoCycle + 1
            local rule = autoRules[ridx] or autoRules[1]
            name, text = rule.name, rule.text
        end
        if name and name ~= '' then
            local dup = false
            for _, x in ipairs(out) do if x.name == name then dup = true end end
            if not dup then out[#out + 1] = { name = name, text = text, mode = m } end
        end
    end
    return out
end

function removeAutoOf(d, name)
    for i = count, 1, -1 do
        local n = notes[i]
        if n.date == d and n.src == 'auto' and (not name or n.name == name) then
            table.remove(notes, i)
            count = count - 1
        end
    end
    if count == 0 then sel = -1 elseif sel > count then sel = count end
    editIdx = -1
end

function toggleSkipAt(c, name)
    c = tonumber(c); name = tostring(name or '')
    if not c or c < 1 or c > cols then return end
    local d = colDate(c)
    local key = d .. '|' .. name
    if autoskips[key] then
        autoskips[key] = nil
    else
        autoskips[key] = true
        autoskips[d] = nil
        removeAutoOf(d, name)
    end
    writeAll(); autoGen(); layout()
    SKIN:Bang('!Log', '“÷÷∆«–ªª ' .. d .. ' ' .. name, 'Notice')
end

function toggleSkipAll(c)
    c = tonumber(c)
    if not c or c < 1 or c > cols then return end
    local d = colDate(c)
    if autoskips[d] then
        autoskips[d] = nil
    else
        autoskips[d] = true
        for k in pairs(autoskips) do
            if k:sub(1, #d + 1) == d .. '|' then autoskips[k] = nil end
        end
        removeAutoOf(d, nil)
    end
    writeAll(); autoGen(); layout()
    SKIN:Bang('!Log', '’˚»’“÷÷∆«–ªª ' .. d, 'Notice')
end

function skipMenu(c)
    c = tonumber(c) or 0
    if SKIPUI.open and SKIPUI.col == c then
        SKIPUI.open = false
    else
        SKIPUI.open = true
        SKIPUI.col = c
    end
    layout()
    SKIN:Bang('!Redraw')
end

function skipClose()
    SKIPUI.open = false
    layout()
    SKIN:Bang('!Redraw')
end

function toggleSkipRow(row)
    row = tonumber(row) or 0
    if not SKIPUI.open or SKIPUI.col < 1 then return end
    local d = colDate(SKIPUI.col)
    local list = rulesForDate(d)
    local it = list[row + 1]
    if not it then return end
    toggleSkipAt(SKIPUI.col, it.name)
end

function toggleSkipAllCur()
    if not SKIPUI.open or SKIPUI.col < 1 then return end
    toggleSkipAll(SKIPUI.col)
end

local WX = { ww = 0, wl = 0, sW = 1, sL = 1 }

local function charCount(s)
    local i, n = 1, 0
    while i <= #s do
        local b = string.byte(s, i)
        if b and b >= 0xA1 then
            local b2 = string.byte(s, i + 1)
            if b2 and b2 >= 0xA1 then i = i + 2 else i = i + 1 end
        else
            i = i + 1
        end
        n = n + 1
    end
    return n
end

local function sliceGBK(s, startChar, lenChar)
    local i, n = 1, 0
    while i <= #s and n < startChar - 1 do
        local b = string.byte(s, i)
        if b and b >= 0xA1 and string.byte(s, i + 1) and string.byte(s, i + 1) >= 0xA1 then i = i + 2 else i = i + 1 end
        n = n + 1
    end
    local from = i
    local cnt = 0
    while i <= #s and cnt < lenChar do
        local b = string.byte(s, i)
        if b and b >= 0xA1 and string.byte(s, i + 1) and string.byte(s, i + 1) >= 0xA1 then i = i + 2 else i = i + 1 end
        cnt = cnt + 1
    end
    return s:sub(from, i - 1)
end

local function estimateW(s, fs)
    s = tostring(s or '')
    local han, half, punct = 0, 0, 0
    local i = 1
    while i <= #s do
        local b = string.byte(s, i)
        if b and b >= 0xA1 and string.byte(s, i + 1) and string.byte(s, i + 1) >= 0xA1 then
            han = han + 1; i = i + 2
        elseif b == 32 then
            punct = punct + 1; i = i + 1
        elseif b and ((b >= 48 and b <= 57) or (b >= 65 and b <= 90) or (b >= 97 and b <= 122)) then
            half = half + 1; i = i + 1
        else
            punct = punct + 1; i = i + 1
        end
    end
    return (han * 1.30 + half * 0.62 + punct * 0.68) * (fs or 9)
end

function marqueeMeasure()
    local fs = rnd(9 * scale)
    local tW = tostring(SKIN:GetVariable('weatherText') or '')
    local tL = tostring(SKIN:GetVariable('lunarText') or '')
    WX.ww = estimateW(tW, fs)
    WX.wl = estimateW(tL, fs)
    marqueeApply()
end

local function bandGeometry()
    local w = tonumber(SKIN:GetVariable('SW')) or 560
    local mw = tonumber(SKIN:GetVariable('mw')) or 230
    local calRight = rnd(194 * scale)
    local bandW = rnd(mw * scale)
    local tries = 0
    while (w - rnd(28 * scale) - bandW) < calRight + rnd(12 * scale) and tries < 2 do
        mw = mw - 10
        bandW = rnd(mw * scale)
        tries = tries + 1
    end
    return w - rnd(16 * scale) - bandW, bandW
end


function marqueeApply()
    local bandX, bandW = bandGeometry()
    local fs = rnd(9 * scale)
    local gap = '   °§   '

    -- ¡Ω∂À∏˜¡Ù LP/RP œÒÀÿ◊ˆΩ•“˛£ªŒƒ◊÷«¯£®LP..LP+bandW£©ÕÍ»´‘⁄Ω•“˛«¯÷ÆÕ‚
    local LP = rnd(10 * scale)
    local RP = rnd(13 * scale)
    local totalW = LP + bandW + RP
    setOpt('RightClip', 'X', bandX - LP)
    setOpt('RightClip', 'Y', rnd(68 * scale))
    setOpt('RightClip', 'Shape', 'Rectangle 0,0,' .. totalW .. ',' .. rnd(68 * scale) .. ' | StrokeWidth 0 | Fill LinearGradient 1')
    --  ÷≤·£∫0=”“µΩ◊Û, 90=œ¬µΩ…œ, 180=◊ÛµΩ”“, 270=…œµΩœ¬£ªÀÆ∆ΩΩ•“˛”√ 180
    setOpt('RightClip', '1', '180 | 72,87,150,0;0'
        .. ' | 72,87,150,255;' .. string.format('%.4f', LP / totalW)
        .. ' | 72,87,150,255;' .. string.format('%.4f', 1 - RP / totalW)
        .. ' | 72,87,150,0;1')
    show('RightClip')
    show('LunarLine')

    local rows = {
        { name = 'WeatherText', y = 0,                 text = tostring(SKIN:GetVariable('weatherText') or ''), a = 'aW', st = 'stW' },
        { name = 'LunarLine',   y = rnd(16 * scale),   text = tostring(SKIN:GetVariable('lunarText') or ''),   a = 'aL', st = 'stL' }
    }

    local weatherTextW = nil
    for _, r in ipairs(rows) do
        local unit = r.text .. gap
        -- ”√“˛≤ÿµƒ µ≤‚¡ø√◊Ãÿ»°’Ê µœÒÀÿøÌ£¨±‹√‚π¿À„ŒÛ≤Ó
        setOpt('RowMeasure', 'FontSize', fs)
        setOpt('RowMeasure', 'Text', r.text)
        SKIN:Bang('!UpdateMeter', 'RowMeasure')
        local textW = math.max(1, rnd(SKIN:GetMeter('RowMeasure'):GetW()))
        if r.name == 'WeatherText' then weatherTextW = textW end
        setOpt('RowMeasure', 'Text', unit)
        SKIN:Bang('!UpdateMeter', 'RowMeasure')
        local unitW = math.max(1, rnd(SKIN:GetMeter('RowMeasure'):GetW()))
        setOpt(r.name, 'Container', 'RightClip')
        setOpt(r.name, 'Y', r.y)
        setOpt(r.name, 'FontSize', fs)
        setOpt(r.name, 'W', bandW)
        setOpt(r.name, 'ClipString', '0')
        if textW <= bandW - 6 then
            WX[r.a] = 0
            WX[r.st] = 0
            setOpt(r.name, 'StringAlign', 'RightTop')
            setOpt(r.name, 'X', LP + bandW - RP)
            setOpt(r.name, 'Text', r.text)
        else
            WX[r.a] = 1
            local off = (tonumber(WX[r.st]) or 0) % unitW
            WX[r.st] = off
            setOpt(r.name, 'StringAlign', 'LeftTop')
            setOpt(r.name, 'X', LP + bandW - RP - off)
            setOpt(r.name, 'Text', unit .. unit .. unit)
        end
    end

    -- weather icon sits just left of the right-aligned current weather text
    local iconName = tostring(SKIN:GetVariable('weatherIcon') or '')
    local iw = rnd(18 * scale)
    local igap = rnd(5 * scale)
    if iconName ~= '' and weatherTextW and WX.aW == 0 and (weatherTextW + igap + iw) <= (bandW - RP - rnd(2 * scale)) then
        setOpt('WeatherIcon', 'ImageName', SKIN:GetVariable('CURRENTPATH') .. '@Resources\\weather\\' .. iconName .. '.png')
        setOpt('WeatherIcon', 'W', iw); setOpt('WeatherIcon', 'H', iw)
        setOpt('WeatherIcon', 'X', bandX + bandW - RP - weatherTextW - igap - iw)
        setOpt('WeatherIcon', 'Y', rnd(68 * scale) + rnd(7 * scale) - rnd(iw / 2))
        show('WeatherIcon')
    else
        hide('WeatherIcon')
    end
    SKIN:Bang('!UpdateMeter', 'WeatherIcon')

    SKIN:Bang('!UpdateMeter', 'WeatherText')
    SKIN:Bang('!UpdateMeter', 'LunarLine')
    SKIN:Bang('!Redraw')
end

-- °Ô µƒ∫ÙŒ¸–ßπ˚£∫FontColor ¿ÔµƒΩ⁄±‰¡ø‘⁄ String …œ≤ªÀ¢–¬£¨∏ƒ”… Lua √ø tick …Ë÷√
function favPulseTick()
    if FAVUI and FAVUI.dimTop then return end
    -- –«±Í±£≥÷ÕÍ»´≤ªÕ∏√˜£∫alpha < 255 ª·»√œ¬≤„µƒ¡∞‰ÙœﬂÕ∏…œ¿¥
    local a = 255
    setOpt('FavBtn', 'FontColor', C.accent .. ',' .. a)
    SKIN:Bang('!UpdateMeter', 'FavBtn')
end

function marqueeAdvance()
    local step = math.max(1, rnd(2 * scale))
    local moved = false
    if WX.aW == 1 then WX.stW = (tonumber(WX.stW) or 0) + step; moved = true end
    if WX.aL == 1 then WX.stL = (tonumber(WX.stL) or 0) + step; moved = true end
    if moved then marqueeApply() end
end

-- ‘§¿¿£∫∞—”“¿∏¡Ω––ÃÊªª≥…≥§Œƒ±æ£¨π€≤Ïπˆ∂Ø”ÎΩ•“˛

-- =====  ’≤ÿø‚ =====
local FAV_FILE, FAV_ALT
local function favPaths()
    local d = resDir()
    FAV_FILE = d .. 'favorites.txt'
    FAV_ALT = d .. 'favorites_alt.txt'
end
pcall(favPaths)

local FAV_MAX = 50
local FAV_PER = 6
local favorites = nil
local favPage = 0
local favOpen = false
FAVUI = { ui = 'normal', hover = -1, rect = {}, scroll = 0 }

function boardLocked()
    return favOpen
end

local function favFile()
    if not FAV_FILE then pcall(favPaths) end
    return FAV_FILE or FAV_ALT
end

local function favRead()
    local f = favFile()
    local data = f and readFile(f) or ''
    local list = {}
    for line in tostring(data):gmatch('[^\r\n]+') do
        if not line:match('^#') then
            local nm, tx, th, rest = line:match('^([^\t]*)\t([^\t]*)\t(%d)\t?(.*)$')
            if nm and nm ~= '' then
                local im, at
                local a, b = rest:match('^([^\t]*)\t(.*)$')
                if a then im, at = a, b else im, at = nil, rest end
                -- æ…Àƒ¡–∏Ò Ω£∫µ⁄ 4 ¡–∆‰ µ «°∏ ’≤ÿ»’∆⁄°π£¨≤ª «Õº√˚
                if im and im:match('^%d%d%d%d%-%d%d%-%d%d$') and (at == nil or at == '') then
                    at = im; im = nil
                end
                list[#list + 1] = { name = nm, text = tx, theme = tonumber(th) or 1,
                    img = (im ~= nil and im ~= '' and im) or nil, at = at }
            end
        end
    end
    return list
end

local function favWrite(list)
    local f = favFile()
    local out = { '#FatFishNote favorites v1' }
    for _, v in ipairs(list) do
        out[#out + 1] = v.name .. '\t' .. v.text .. '\t' .. tostring(v.theme or 1) .. '\t' .. (v.img or '') .. '\t' .. (v.at or '')
    end
    if f then
        local fd = io.open(f, 'wb')
        if fd then
            fd:write(table.concat(out, '\r\n') .. '\r\n')
            fd:close()
        end
    end
    favorites = list
end

function favLoad()
    if not favorites then favorites = favRead() end
    return favorites
end

function favCount() return #favLoad() end

-- Õ‚≤ø∏ƒπ˝ favorites.txt ∫Û£¨∂™∆˙ª∫¥Ê÷ÿ–¬∂¡
-- ø’∂Ø◊˜£∫»√√Ê∞Â±æ…Ì≥‘µÙµ„ª˜£¨±‹√‚¥©Õ∏µΩ’⁄’÷¥•∑¢πÿ±’
function favNop() end

function favReload()
    favorites = nil
    return favLoad()
end

local function favHideAll()
    hide('FavMask'); hide('FavPanel'); hide('FavTitle'); hide('FavHint')
    hide('FavPrev'); hide('FavNext'); hide('FavClose'); hide('FavEmpty'); hide('FavBlocker')
    hide('FavBar'); hide('FavBarThumb')
    for i = 0, FAV_PER - 1 do
        hide('FavShape' .. i); hide('FavText' .. i)
    end
end


-- ’⁄’÷”Î¿πΩÿ≤„∏˙ÀÊµ±«∞¥∞ø⁄≥ﬂ¥Á£®–¬Ω®¡–µº÷¬¥∞ø⁄±‰øÌ ±µ˜”√£©
function favMaskFit()
    local w = tonumber(SKIN:GetVariable('SW')) or 560
    local h = tonumber(SKIN:GetVariable('SH')) or 380
    setOpt('FavMask', 'X', 0); setOpt('FavMask', 'Y', 0)
    setOpt('FavMask', 'Shape', 'Rectangle 0,0,' .. (w - 1) .. ',' .. (h - 1) .. ',' .. rnd(16 * scale) .. ' | Fill Color 8,10,18,170 | StrokeWidth 0')
    setOpt('FavBlocker', 'X', 0); setOpt('FavBlocker', 'Y', 0)
    setOpt('FavBlocker', 'W', w); setOpt('FavBlocker', 'H', h)
    SKIN:Bang('!UpdateMeter', 'FavMask')
    SKIN:Bang('!UpdateMeter', 'FavBlocker')
end

function favRender()
    local w = tonumber(SKIN:GetVariable('SW')) or 560
    local h = tonumber(SKIN:GetVariable('SH')) or 380
    local list = favLoad()
    -- πˆ∂Øƒ£–Õ£∫FavUI.scroll = µ±«∞∂•≤øÃıƒøœ¬±Í£®0 ª˘£©
    local maxScroll = math.max(0, #list - FAV_PER)
    FAVUI.scroll = clamp(tonumber(FAVUI.scroll) or 0, 0, maxScroll)
    local scroll = FAVUI.scroll

    if FAVUI.hover < 0 then
        hide('SelRing')
        if swMetersExist() then for k = 1, 4 do hide('Sw_' .. k) end end
    end
    local shown = math.min(FAV_PER, math.max(0, #list - scroll))
    local pw = math.min(rnd(380 * scale), w - rnd(48 * scale))
    local rowH = rnd(44 * scale)
    -- ∏ﬂ∂»∞¥°∏“ª∆¡πÃ∂®–– ˝°π£¨Ãıƒø∂‡ ±≤ªÀÊπˆ∂Ø∂∂∂Ø
    local rowsShown = math.max(1, math.min(FAV_PER, #list))
    local ph = rnd(74 * scale) + rowsShown * rowH + rnd(30 * scale)
    if #list == 0 then ph = rnd(140 * scale) end
    local px = rnd((w - pw) / 2)
    -- ◊›œÚ≤ª‘Ÿæ”÷–£∫πÃ∂®¬‰‘⁄¡–Õ∑…‘œ¬∑Ω£¨‘ –Ì√Ê∞Âµ◊≤ø≥¨≥ˆ±≥æ∞
    local _, _, _, hdr = metrics()
    local py = rnd(hdr + 8 * scale)
    FAVUI.panel = { x = px, y = py, w = pw, h = ph }

    show('FavBlocker')
    favMaskFit()
    show('FavMask')

    setOpt('FavPanel', 'X', px); setOpt('FavPanel', 'Y', py)
    setOpt('FavPanel', 'Shape', 'Rectangle 0,0,' .. pw .. ',' .. ph .. ',' .. rnd(14 * scale)
        .. ' | Fill Color 30,34,54,250 | StrokeWidth 1 | Stroke Color ' .. C.accent .. ',70')
    show('FavPanel')

    setOpt('FavTitle', 'X', px + rnd(18 * scale)); setOpt('FavTitle', 'Y', py + rnd(16 * scale))
    setOpt('FavTitle', 'FontSize', rnd(11 * scale))
    setOpt('FavTitle', 'Text', ' ’≤ÿ °§ ' .. #list .. ' Ãı')
    show('FavTitle')

    setOpt('FavClose', 'X', px + pw - rnd(20 * scale)); setOpt('FavClose', 'Y', py + rnd(18 * scale))
    setOpt('FavClose', 'FontSize', rnd(10 * scale))
    show('FavClose')

    setOpt('FavHint', 'X', px + pw / 2); setOpt('FavHint', 'Y', py + ph - rnd(20 * scale))
    setOpt('FavHint', 'FontSize', rnd(7 * scale))
    setOpt('FavHint', 'Text', 'µ„ª˜ª÷∏¥ °§ ÕœΩ¯øÚ…æ≥˝ °§ µ„ø’∞◊πÿ±’')
    show('FavHint')

    if #list == 0 then
        setOpt('FavEmpty', 'X', px + pw / 2); setOpt('FavEmpty', 'Y', py + ph / 2)
        setOpt('FavEmpty', 'FontSize', rnd(9 * scale))
        setOpt('FavEmpty', 'Text', 'ªπ√ª”– ’≤ÿµƒ±„«©')
        show('FavEmpty')
    else
        hide('FavEmpty')
    end

    for i = 0, FAV_PER - 1 do
        local idx = scroll + i + 1
        local it = list[idx]
        if it then
            local ry = py + rnd(52 * scale) + i * rowH
            local rw = pw - rnd(24 * scale)
            local rh = rowH - rnd(6 * scale)
            FAVUI.rect[i] = { x = px + rnd(12 * scale), y = ry, w = rw, h = rh,
                              theme = clamp(tonumber(it.theme) or 1, 1, 4) }
            local th = THEMES[FAVUI.rect[i].theme]
            setOpt('FavShape' .. i, 'X', FAVUI.rect[i].x); setOpt('FavShape' .. i, 'Y', ry)
            setOpt('FavShape' .. i, 'Shape', 'Rectangle 0,0,' .. rw .. ',' .. rh
                .. ',' .. rnd(8 * scale) .. ' | Fill Color ' .. th.card .. ' | StrokeWidth 1 | Stroke Color ' .. th.stroke .. ')')
            show('FavShape' .. i)
            local label = 'FavText' .. i
            setOpt(label, 'X', FAVUI.rect[i].x + rnd(10 * scale)); setOpt(label, 'Y', ry + rnd(5 * scale))
            setOpt(label, 'W', rw - rnd(16 * scale))
            setOpt(label, 'H', rh - rnd(8 * scale))
            setOpt(label, 'FontSize', rnd(8 * scale))
            setOpt(label, 'FontColor', th.head)
            setOpt(label, 'ClipString', '1')
            setOpt(label, 'Text', '[' .. it.name .. ']' .. '\n' .. it.text)
            show(label)
        else
            hide('FavShape' .. i); hide('FavText' .. i)
        end
    end

    if maxScroll > 0 then
        setOpt('FavPrev', 'X', px + pw - rnd(64 * scale)); setOpt('FavPrev', 'Y', py + rnd(18 * scale))
        setOpt('FavPrev', 'Text', '°¯'); setOpt('FavPrev', 'FontSize', rnd(9 * scale))
        setOpt('FavPrev', 'FontColor', scroll > 0 and '' .. C.text .. ',230' or '' .. C.text .. ',70')
        show('FavPrev')
        setOpt('FavNext', 'X', px + pw - rnd(46 * scale)); setOpt('FavNext', 'Y', py + rnd(18 * scale))
        setOpt('FavNext', 'Text', '®ã'); setOpt('FavNext', 'FontSize', rnd(9 * scale))
        setOpt('FavNext', 'FontColor', scroll < maxScroll and '' .. C.text .. ',230' or '' .. C.text .. ',70')
        show('FavNext')
    else
        hide('FavPrev'); hide('FavNext')
    end

    -- ”“≤‡Ω¯∂»Ãı£∫Ãı ˝≥¨π˝“ª∆¡≤≈œ‘ æ
    if maxScroll > 0 then
        local barX = px + pw - rnd(7 * scale)
        local barY = py + rnd(52 * scale)
        local barH = rowsShown * rowH - rnd(8 * scale)
        local thumbH = math.max(rnd(24 * scale), rnd(barH * FAV_PER / #list))
        local thumbY = barY + rnd((barH - thumbH) * (scroll / maxScroll))
        FAVUI.bar = { y = barY, h = barH, thumbH = thumbH }
        setOpt('FavBar', 'X', barX); setOpt('FavBar', 'Y', barY)
        setOpt('FavBar', 'Shape', 'Rectangle 0,0,' .. rnd(4 * scale) .. ',' .. barH .. ',' .. rnd(2 * scale) .. ' | Fill Color ' .. C.text .. ',40 | StrokeWidth 0')
        setOpt('FavBarThumb', 'X', barX); setOpt('FavBarThumb', 'Y', thumbY)
        setOpt('FavBarThumb', 'Shape', 'Rectangle 0,0,' .. rnd(4 * scale) .. ',' .. thumbH .. ',' .. rnd(2 * scale) .. ' | Fill Color ' .. C.accent .. ',200 | StrokeWidth 0')
        show('FavBar'); show('FavBarThumb')
    else
        hide('FavBar'); hide('FavBarThumb')
    end

    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

function placeFavSwatches(i)
    -- ÷ª∏∫‘∞⁄Œª÷√£®≤ªœ‘ æ£©£ªœ‘ æ”Î∏¸–¬”…µ˜”√∑ΩÕ≥“ª≈˙¡ø◊ˆ
    local r = FAVUI.rect[i]
    if not r then return end
    local rad = math.max(3, rnd(7 * scale))
    if swMetersExist() then for k = 1, 4 do hide('Sw_' .. k) end end
    if swMetersExist() then for k = 1, 4 do
        local n = 'Sw_' .. k
        local swCol = (THEMES[k] and THEMES[k].accent) or SWATCH_COLORS[k]
        setOpt(n, 'Shape', 'Ellipse ' .. rad .. ',' .. rad .. ',' .. rad .. ',' .. rad
            .. ' | Fill Color ' .. swCol .. ',255 | StrokeWidth 0')
        setOpt(n, 'X', r.x + r.w - rnd((24 + 18 * (5 - k)) * scale) - rad)
        setOpt(n, 'Y', r.y + rnd(10 * scale) - rad)
    end
    end
end

function hoverFav(i)
    if not favOpen then return end
    -- √Ê∞Â∏’¥Úø™µƒ 0.35 √Îƒ⁄∫ˆ¬‘–¸∏°£® Û±Í∂‡∞Î“—æ≠—π‘⁄ƒ≥∏ˆÃıƒø…œ£©£¨
    -- ÷Æ∫Û’˝≥£œÏ”¶£¨≤ª‘ŸÕÃµÙ”√ªßµƒµ⁄“ª¥Œ“∆∂Ø
    if FAVUI.skipUntil and os.clock() < FAVUI.skipUntil then return end
    i = tonumber(i) or 0
    local r = FAVUI.rect[i]
    if not r then return end
    FAVUI.hover = i
    local th = THEMES[clamp(r.theme or 1, 1, 4)]
    local inset = rnd(2 * scale)
    -- 1) œ»≤ÿ
    hide('SelRing')
    if swMetersExist() then for k = 1, 4 do hide('Sw_' .. k) end end
    -- 2) ‘Ÿ∏ƒº∏∫Œ
    setOpt('SelRing', 'X', r.x - inset); setOpt('SelRing', 'Y', r.y - inset)
    setOpt('SelRing', 'Shape', 'Rectangle 0,0,' .. (r.w + inset * 2) .. ',' .. (r.h + inset * 2)
        .. ',' .. rnd(10 * scale) .. ' | Fill Color 0,0,0,0 | StrokeWidth ' .. math.max(1, rnd(2 * scale))
        .. ' | Stroke Color ' .. th.accent .. ',255')
    placeFavSwatches(i)
    -- 3) ≈˙¡ø∏¸–¬“ª¥Œ£¨‘ŸÕ≥“ªœ‘ æ
    SKIN:Bang('!UpdateMeter', '*')
    show('SelRing')
    if swMetersExist() then for k = 1, 4 do show('Sw_' .. k) end end
    SKIN:Bang('!Redraw')
end

function leaveFav()
    FAVUI.hover = -1
    if swMetersExist() then for k = 1, 4 do hide('Sw_' .. k) end end
    hide('SelRing')
    SKIN:Bang('!Redraw')
end

function setFavTheme(k)
    if not favOpen or not FAVUI.hover or FAVUI.hover < 0 then return end
    local list = favLoad()
    local idx = FAVUI.scroll + FAVUI.hover + 1
    if not list[idx] then return end
    list[idx].theme = clamp(tonumber(k) or 1, 1, 4)
    favWrite(list)
    favRender()
    hoverFav(FAVUI.hover)
end

function favIsOpen() return favOpen end

-- =====  ’≤ÿÕœ≥ˆ£∫ÕœµΩ¡– = ª÷∏¥£¨ÕœµΩ–¬Ω®øÚ = ÷±Ω”…æ≥˝ =====
local 
-- øøΩ¸¥∞ø⁄”“±ﬂ‘µ ±£¨∞—¬‰µ„Õ∆µΩ°∏œ¬“ª¡–°π£¨≤ª”√æ´»∑‘Ωπ˝¡–±ﬂΩÁ
function favEdgeX(x)
    local w = tonumber(SKIN:GetVariable('SW')) or 560
    if x and x > w - rnd(40 * scale) then
        local margin, cardW, gapX = metrics()
        return margin + cols * (cardW + gapX) + rnd(4)
    end
    return x
end

function favZoneHit(x, y)
    local z = lastZone
    return z and x >= z.x and x <= z.x + z.w and y >= z.y and y <= z.y + z.h
end

local 
-- –¬Ω®«¯ª÷∏¥≥…ƒ¨»œ—˘ Ω£®—’…´ + Œƒ◊÷£©£¨πÿ±’√Ê∞Â∫ÕΩ· ¯Õœ◊ß∂º“™µ˜
function newZoneReset()
    if not lastZone then return end
    -- √Ê∞Âø™◊≈ ±±£≥÷—π∞µ£¨±∞——’…´∂•ªÿ∏ﬂ¡¡
    local dim = FAVUI and FAVUI.dimTop
    local strokeA = dim and 25 or 110
    local fillA = dim and 10 or 38
    local textA = dim and 90 or 255
    setOpt('NewZone', 'Shape', 'Rectangle 0,0,' .. lastZone.w .. ',' .. lastZone.h .. ',8 | Fill Color ' .. C.accent .. ',' .. fillA .. ' | StrokeWidth 2 | Stroke Color ' .. C.accent .. ',' .. strokeA .. ' | ' .. zoneDashSpec(lastZone.w, lastZone.h))
    zoneAnimOffset = 0
    setOpt('NewZoneText', 'Text', 'Õœ≥ˆ–¬±„«©')
    setOpt('NewZoneText', 'FontColor', C.accent .. ',' .. textA)
    SKIN:Bang('!UpdateMeter', 'NewZone')
    SKIN:Bang('!UpdateMeter', 'NewZoneText')
end

function favZonePaint(active)
    if active then
        setOpt('NewZone', 'Shape', 'Rectangle 0,0,' .. lastZone.w .. ',' .. lastZone.h .. ',6 | Fill Color 200,60,60,40 | StrokeWidth 2 | Stroke Color 255,90,90,240')
        setOpt('NewZoneText', 'Text', '÷±Ω”…æ≥˝')
        setOpt('NewZoneText', 'FontColor', '255,150,150,255')
    else
        newZoneReset()
    end
    SKIN:Bang('!UpdateMeter', 'NewZone')
    SKIN:Bang('!UpdateMeter', 'NewZoneText')
end

function favDragStart(i)
    if cardClicksLocked() then return end
    if not favOpen then return end
    i = tonumber(i) or 0
    local r = FAVUI.rect[i]
    if not r then return end
    local list = favLoad()
    local idx = FAVUI.scroll + i + 1
    local it = list[idx]
    if not it then return end
    FAVUI.drag = i
    FAVUI.dragAbs = idx
    FAVUI.grabDX = nil
    FAVUI.grabDY = nil
    FAVUI.originX = nil
    FAVUI.originY = nil
    FAVUI.visited = false
    FAVUI.moved = false
    FAVUI.dragText = it.text
    FAVUI.dragName = it.name
    FAVUI.dragTheme = it.theme
    setOpt('GhostCard', 'Shape', 'Rectangle 0,0,' .. rnd(160 * scale) .. ',' .. rnd(40 * scale) .. ',' .. rnd(6 * scale) .. ' | Fill Color 40,36,70,210 | StrokeWidth 1 | Stroke Color ' .. C.accent .. ',170')
    setOpt('GhostName', 'Text', it.name)
    setOpt('GhostText', 'Text', it.text)
    setOpt('GhostName', 'X', lastDragX and (lastDragX - rnd(60 * scale)) or 200)
    setOpt('GhostName', 'Y', lastDragY and (lastDragY - rnd(30 * scale)) or 200)
    setOpt('GhostName', 'StringAlign', 'CenterCenter')
    setOpt('GhostName', 'FontSize', rnd(9 * scale))
    show('GhostCard'); show('GhostName')
    hide('GhostText')
    -- ∆ÕœÀ≤º‰æÕ∞—…œ√Êµƒ–¬Ω®«¯∏ƒ≥…°∏÷±Ω”…æ≥˝°πµƒ∫Ï…´Ã¨
    favZonePaint(true)
end

function dragFav(x, y)
    if not FAVUI.visited then
        FAVUI.originX, FAVUI.originY = x, y
        FAVUI.visited = true
    end
    local dx, dy = x - FAVUI.originX, y - FAVUI.originY
    if math.sqrt(dx * dx + dy * dy) > 8 then FAVUI.moved = true end
    -- ‘§¿¿øÚπÃ∂®Ã˘‘⁄÷∏’Î”“œ¬£¨Œª÷√÷ª”…÷∏’Îæˆ∂®£¨≤ª ‹¿˙ ∑◊¥Ã¨”∞œÏ
    local r0 = FAVUI.rect[FAVUI.drag]
    local gw = r0 and r0.w or rnd(240 * scale)
    local gh = r0 and r0.h or rnd(50 * scale)
    local gx = x + rnd(12 * scale)
    local gy = y + rnd(12 * scale)
    local ex = favEdgeX(x)
    local z = favZoneHit(x, y)
    if z then
        favZonePaint(true)
        setOpt('GhostCard', 'Shape', 'Rectangle 0,0,' .. gw .. ',' .. gh .. ',' .. rnd(6 * scale) .. ' | Fill Color 60,30,40,210 | StrokeWidth 1 | Stroke Color 255,110,110,220')
        hide('DropHint')
        show('GhostCard'); show('GhostName'); show('GhostText')
        setOpt('GhostCard', 'X', gx); setOpt('GhostCard', 'Y', gy)
        setOpt('GhostName', 'X', gx + rnd(14 * scale)); setOpt('GhostName', 'Y', gy + rnd(8 * scale))
        setOpt('GhostText', 'X', gx + rnd(14 * scale)); setOpt('GhostText', 'Y', gy + rnd(40 * scale))
        SKIN:Bang('!UpdateMeter', 'GhostCard')
        SKIN:Bang('!UpdateMeter', 'GhostName')
        SKIN:Bang('!UpdateMeter', 'GhostText')
        SKIN:Bang('!Redraw')
        return
    end
    favZonePaint(true)
    setOpt('GhostCard', 'Shape', 'Rectangle 0,0,' .. gw .. ',' .. gh .. ',' .. rnd(6 * scale) .. ' | Fill Color 40,36,70,210 | StrokeWidth 1 | Stroke Color ' .. C.accent .. ',170')
    if fixedHit(x, y) then
        -- ÷∏œÚ≥£◊§«¯£∫‘§¿¿øÚ¬‰‘⁄≥£◊§«¯µƒœ¬“ª∏ˆø’Œª£¨∂¯≤ª « ±º‰¡–
        local margin, cardW, gapX, header = metrics()
        local fr = fixedSlotAt(y)
        FAVUI.dropPinSlot = fr
        local fy = header + math.min(math.max(0, (rows or 1) - 1), math.max(0, fr - (FIXUI and FIXUI.scroll or 0) - 1)) * pitch
        showDropHint(margin, fy, cardW, { theme = FAVUI.dragTheme }, C.accent)
        setOpt('GhostCard', 'X', gx); setOpt('GhostCard', 'Y', gy)
        setOpt('GhostName', 'X', gx + rnd(14 * scale)); setOpt('GhostName', 'Y', gy + rnd(8 * scale))
        setOpt('GhostText', 'X', gx + rnd(14 * scale)); setOpt('GhostText', 'Y', gy + rnd(40 * scale))
        SKIN:Bang('!UpdateMeter', 'GhostCard')
        SKIN:Bang('!UpdateMeter', 'GhostName')
        SKIN:Bang('!UpdateMeter', 'GhostText')
        SKIN:Bang('!Redraw')
        FAVUI.dropCol = nil
        FAVUI.dropRow = nil
        return
    end
    local c, r, ok = targetCellSmart(ex, y)
    if ok and c and c >= 1 then
        local _, cardW = metrics()
        local ir = insertRowAt(c, r, y)
        showInsertHint(c, ir, cardW, { theme = FAVUI.dragTheme })
        FAVUI.dropCol = c
        FAVUI.dropRow = ir
    else
        hide('DropHint')
        FAVUI.dropCol = nil
        FAVUI.dropRow = nil
    end
    setOpt('GhostCard', 'X', gx); setOpt('GhostCard', 'Y', gy)
    setOpt('GhostName', 'X', gx + rnd(14 * scale)); setOpt('GhostName', 'Y', gy + rnd(8 * scale))
    setOpt('GhostText', 'X', gx + rnd(14 * scale)); setOpt('GhostText', 'Y', gy + rnd(40 * scale))
    SKIN:Bang('!UpdateMeter', 'GhostCard')
    SKIN:Bang('!UpdateMeter', 'GhostName')
    SKIN:Bang('!UpdateMeter', 'GhostText')
    SKIN:Bang('!Redraw')
end

function favDrop(x, y)
    local i = FAVUI.drag
    if not i then return end
    x = tonumber(x) or lastDragX
    y = tonumber(y) or lastDragY
    SKIN:Bang('!CommandMeasure', 'MeasureMouse', 'Stop')
    hide('DropHint')
    hide('GhostCard'); hide('GhostName'); hide('GhostText')
    favZonePaint(false)
    FAVUI.drag = nil
    FAVUI.dropping = true          -- ¬‰µ„º∆À„∆⁄º‰»‘À„°∏Õœ◊ß÷–°π£¨∑Ò‘Ú buildColumns ª·≤√µÙ–¬¡–
    FAVUI.justDropped = os.clock()
    local list = favLoad()
    local idx = FAVUI.dragAbs or (FAVUI.scroll + i + 1)
    local pnl = FAVUI.panel
    local inPanel = pnl and x and y and x >= pnl.x and x <= pnl.x + pnl.w and y >= pnl.y and y <= pnl.y + pnl.h
    if not FAVUI.moved or inPanel then
        -- ÷ª ««·ÕœªÚ‘⁄√Ê∞Âƒ⁄À… ÷£∫≤ª∏ƒ±‰ ’≤ÿ◊¥Ã¨
        FAVUI.dropping = nil
        newZoneReset()
        if favOpen then favRender() end
        SKIN:Bang('!Redraw')
        return
    end
    if not list[idx] then favRender(); return end
    if x and y and favZoneHit(x, y) then
        favDelete(idx)                    -- –¥ªÿ ’º«¬º∫Û…æ≥˝
    elseif x and y and fixedHit(x, y) then
        -- ÕœΩ¯≥£◊§«¯£∫ª÷∏¥≥…πÃ∂®±„«©£®≤ª¬‰»’∆⁄¡–£©£¨∞¥‘§¿¿Œª≤Â»Î
        favRestore(idx, todayStr(), nil, true, FAVUI.dropPinSlot)
        FAVUI.dropping = nil
        layout()
        favMaskFit()
        newZoneReset()
        if favOpen then favRender() end
        SKIN:Bang('!UpdateMeter', '*')
        SKIN:Bang('!Redraw')
        return
    else
        local ex = favEdgeX(x or 0)
        local c, r, ok = targetCellSmart(ex, y or 0)
        if ok and c and c >= 1 then
            favRestore(idx, colDate(c), insertRowAt(c, r, y or 0))
        end
    end
    FAVUI.dropping = nil
    -- ¬‰µ„»∑∂®∫Û∞¥°∏∑«Õœ◊ß°π÷ÿ≈≈“ª¥Œ£¨»√ buildColumns ≤√µÙŒ≤≤øø’¡–°¢¥∞ø⁄Àıªÿ»•
    layout()
    favMaskFit()
    newZoneReset()
    if favOpen then favRender() end
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end


--  ’≤ÿ√Ê∞Â¥Úø™ ±Õ≥“ªπÿµÙµ◊≤„√◊Ãÿµƒ tooltip£®ToolTipHidden=1£©£¨πÿ±’ ±ª÷∏¥

-- √Ê∞Â¥Úø™ ±£¨∞—Œª”⁄’⁄’÷÷Æ…œµƒΩ⁄µ„£®–¬Ω®«¯Œƒ◊÷/±ﬂøÚ°¢°Ô£©—π≥…∞ÎÕ∏√˜£¨ ”æı…œ±ª∏«◊°
function favDimTop(on)
    FAVUI.dimTop = on and true or false
    if on then
        setOpt('NewZoneText', 'FontColor', C.accent .. ',90')
        setOpt('NewZoneHint', 'FontColor', '' .. C.text .. ',50')
        setOpt('FavBtn', 'FontColor', C.accent .. ',110')
        setOpt('NewZone', 'Shape', 'Rectangle 0,0,' .. (lastZone and lastZone.w or 178) .. ',' .. (lastZone and lastZone.h or 44) .. ',8 | Fill Color ' .. C.accent .. ',10 | StrokeWidth 2 | Stroke Color ' .. C.accent .. ',25 | ' .. zoneDashSpec(lastZone and lastZone.w or 178, lastZone and lastZone.h or 44))
        zoneAnimOffset = 0
    else
        setOpt('NewZoneText', 'FontColor', C.accent .. ',255')
        setOpt('NewZoneHint', 'FontColor', '' .. C.text .. ',110')
        setOpt('NewZone', 'Shape', 'Rectangle 0,0,' .. (lastZone and lastZone.w or 178) .. ',' .. (lastZone and lastZone.h or 44) .. ',8 | Fill Color ' .. C.accent .. ',38 | StrokeWidth 2 | Stroke Color ' .. C.accent .. ',110 | ' .. zoneDashSpec(lastZone and lastZone.w or 178, lastZone and lastZone.h or 44))
        zoneAnimOffset = 0
        setOpt('FavBtn', 'FontColor', C.accent .. ',255')
    end
    for _, n in ipairs({ 'NewZone', 'NewZoneText', 'NewZoneHint', 'FavBtn' }) do
        SKIN:Bang('!UpdateMeter', n)
    end
end

function favTipsHidden(hide)
    -- When the favorites overlay is open, hide underlying tooltips. On close, only
    -- FavBtn may come back (and only if the Help-tab switch enables icon hints);
    -- everything else stays hidden so the board remains tooltip-free.
    local names = {}
    for i = 0, MAXN - 1 do
        names[#names + 1] = 'Name' .. i
        names[#names + 1] = 'Del' .. i
        names[#names + 1] = 'Text' .. i
    end
    for k = 1, 4 do names[#names + 1] = 'Sw_' .. k end
    names[#names + 1] = 'NewZone'
    names[#names + 1] = 'FavBtn'
    for _, n in ipairs(names) do
        local m = SKIN:GetMeter(n)
        if m then
            local hidden = hide and true or not (boardHintTipsOn and n == 'FavBtn')
            setOpt(n, 'ToolTipHidden', hidden and '1' or '0')
        end
    end
    SKIN:Bang('!UpdateMeter', '*')
end


-- ===== ”“º¸Õœ∂Ø£∫∏¥÷∆“ª’≈±„«©µΩƒø±ÍŒª÷√£®‘≠±„«©≤ª∂Ø£©=====
COPY = { idx = nil, pending = false, moved = false, x = 0, y = 0 }

function beginCopy(i, mname, mx, my)
    if cardClicksLocked() then return end
    if boardLocked() then return end
    i = tonumber(i); mx = tonumber(mx) or 0; my = tonumber(my) or 0
    if not i or i < 1 or i > count or not notes[i] then return end
    local m = SKIN:GetMeter(tostring(mname))
    local ax, ay = 0, 0
    if m then ax = m:GetX(true) or 0; ay = m:GetY(true) or 0 end
    COPY.idx = i
    COPY.pending = true
    COPY.moved = false
    COPY.x = ax + mx
    COPY.y = ay + my
    COPY.sx = COPY.x
    COPY.sy = COPY.y
    local cardM = SKIN:GetMeter('Card' .. (i - 1))
    local cx, cy = 0, 0
    if cardM then cx = cardM:GetX(true) or 0; cy = cardM:GetY(true) or 0 end
    COPY.grabDX = COPY.sx - cx
    COPY.grabDY = COPY.sy - cy
    COPY.shown = false
end

function dragCopy(x, y)
    if not COPY.idx then return end
    local dx, dy = x - COPY.sx, y - COPY.sy
    local minPx = math.max(10, rnd(18 * scale))
    if COPY.pending and math.sqrt(dx * dx + dy * dy) < minPx then return end
    COPY.pending = false
    COPY.moved = true
    show('CopyCatcher')
    hoverIdx = -1; refreshDel(); hide('SelRing')
    local n = notes[COPY.idx]
    if not n then return end
    if not COPY.shown then
        COPY.shown = true
        paintGhostCard(n, C.accent .. ',190')
        SKIN:Bang('!UpdateMeter', 'GhostCard'); SKIN:Bang('!UpdateMeter', 'GhostName'); SKIN:Bang('!UpdateMeter', 'GhostText')
        show('GhostCard'); show('GhostName'); show('GhostText')
    end
    ghostFollowXY(x, y, COPY.grabDX, COPY.grabDY)
    if fixedHit(x, y) then
        local margin, cardW, gapX, header = metrics()
        local fr = fixedSlotAt(y)
        COPY.fixedSlot = fr
        COPY.col, COPY.row = nil, nil
        local fy = header + math.min(math.max(0, (rows or 1) - 1), math.max(0, fr - (FIXUI and FIXUI.scroll or 0) - 1)) * pitch
        showDropHint(margin, fy, cardW, n, C.accent)
        SKIN:Bang('!UpdateMeter', 'DropHint')
        SKIN:Bang('!Redraw')
        return
    end
    COPY.fixedSlot = nil
    local c, r, ok = targetCellSmart(x, y)
    if ok and c and c >= 1 and r then
        local _, cardW = metrics()
        local f = landingRowForInsert(c, r, y)
        showInsertHint(c, f, cardW, n)
        COPY.col, COPY.row = c, f
        -- after expansion, move the ghost inside the new bounds on the same event
        ghostFollowXY(x, y, COPY.grabDX, COPY.grabDY)
    else
        hide('DropHint')
        COPY.col, COPY.row = nil, nil
    end
    SKIN:Bang('!Redraw')
end

function dropCopy(x, y)
    local i = COPY.idx
    if not i then return end
    hide('CopyCatcher')
    x = tonumber(x) or COPY.x
    y = tonumber(y) or COPY.y
    local moved = COPY.moved
    local c, r = COPY.col, COPY.row
    local fr = COPY.fixedSlot
    -- fallback only when dragCopy never got a valid target; keep COPY state alive so expansion persists
    if moved and (not c or not r) and x and y and not fixedHit(x, y) then
        local cc, rr, ok = targetCellSmart(x, y)
        if ok and cc and cc >= 1 then c, r = cc, landingRowForInsert(cc, rr, y) end
    end
    COPY.idx = nil; COPY.pending = false; COPY.moved = false
    COPY.col, COPY.row = nil, nil
    COPY.fixedSlot = nil
    SKIN:Bang('!CommandMeasure', 'MeasureMouseR', 'Stop')
    hide('DropHint')
    hideGhost()
    if not moved then
        -- right-click (no real drag): open the picker; 6-18px jitter is a short drag
        -- and cancels silently instead of duplicating or popping the picker.
        hideGhost()
        local dist = 0
        if COPY.sx and COPY.sy then dist = math.sqrt((x - COPY.sx) ^ 2 + (y - COPY.sy) ^ 2) end
        if dist > math.max(4, rnd(6 * scale)) then return end
        pickImgStart(i)
        return
    end
    local src = notes[i]
    if not src then layout(); return end
    -- into fixed area: copy directly pins; dropping on its own slot also duplicates now
    if fixedHit(x, y) then
        local slot = fr or fixedSlotAt(y)
        insertPinnedAt(slot, { date = src.date, name = src.name, text = src.text, src = 'user', theme = src.theme, img = src.img })
        writeAll(); layout(); autoGen(); layout()
        SKIN:Bang('!UpdateMeter', '*')
        SKIN:Bang('!Redraw')
        return
    end
    if c and c >= 1 and r then
        local d = colDate(c)
        insertAt(d, math.max(1, r), { date = d, name = src.name, text = src.text, src = 'user', theme = src.theme, img = src.img })
        writeAll()
        layout()
        autoGen()
        layout()
    end
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end


-- ===== ”“º¸Õœ∂Ø ’≤ÿÃıƒø£∫∏¥÷∆µΩ∞Â◊”£¨ ’≤ÿ±£¡Ù =====
function beginFavCopy(i)
    if cardClicksLocked() then return end
    if not favOpen then return end
    local n = tonumber(i) or 0
    local list = favLoad()
    local idx = (FAVUI.scroll or 0) + n + 1
    local it = list[idx]
    if not it then return end
    FAVUI.favCopy = { i = n, idx = idx, pending = true, moved = false }
    setOpt('GhostCard', 'Shape', 'Rectangle 0,0,' .. rnd(160 * scale) .. ',' .. rnd(40 * scale) .. ',' .. rnd(6 * scale)
        .. ' | Fill Color 34,44,58,210 | StrokeWidth 1 | Stroke Color ' .. C.accentBlue .. ',190')
    setOpt('GhostName', 'Text', it.name)
    setOpt('GhostText', 'Text', it.text)
    setOpt('GhostName', 'FontSize', rnd(9 * scale))
end

function dragFavCopy(x, y)
    local st = FAVUI.favCopy
    if not st or not st.pending and not st.moved then return end
    if st.pending then
        if not st.sx then st.sx, st.sy = x, y end
        if math.sqrt((x - st.sx) ^ 2 + (y - st.sy) ^ 2) < 6 then return end
        st.pending = false
        st.moved = true
        show('CopyCatcher')
    end
    local list = favLoad()
    local it = list[st.idx]
    if not it then return end
    local gx = x - rnd(80 * scale)
    local gy = y - rnd(20 * scale)
    setOpt('GhostCard', 'X', gx); setOpt('GhostCard', 'Y', gy)
    setOpt('GhostName', 'X', gx + rnd(14 * scale)); setOpt('GhostName', 'Y', gy + rnd(8 * scale))
    setOpt('GhostText', 'X', gx + rnd(14 * scale)); setOpt('GhostText', 'Y', gy + rnd(40 * scale))
    show('GhostCard'); show('GhostName'); show('GhostText')

    local c, r, ok = targetCellSmart(x, y)
    if ok and c and c >= 1 and r then
        local _, cardW = metrics()
        local f = landingRowForInsert(c, r, y)
        showInsertHint(c, f, cardW, it)
        FAVUI.favCopy.col, FAVUI.favCopy.row = c, f
    else
        hide('DropHint')
        FAVUI.favCopy.col, FAVUI.favCopy.row = nil, nil
    end
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

function dropFavCopy(x, y)
    local st = FAVUI.favCopy
    if not st then return end
    hide('CopyCatcher')
    local idx = st.idx
    local moved = st.moved
    local c, r = st.col, st.row
    if moved and (not c or not r) and x and y and not favZoneHit(x, y) and not fixedHit(x, y) then
        local cc, rr, ok = targetCellSmart(x, y)
        if ok and cc and cc >= 1 then c, r = cc, landingRowForInsert(cc, rr, y) end
    end
    FAVUI.favCopy = nil
    hide('DropHint')
    hideGhost()
    SKIN:Bang('!CommandMeasure', 'MeasureMouseR', 'Stop')
    if not moved then return end

    -- ÕœΩ¯–¬Ω®«¯ = …æ≥˝∏√ ’≤ÿ
    if x and y and favZoneHit(x, y) then
        favDelete(idx)
        favRender()
        SKIN:Bang('!Redraw')
        return
    end

    if x and y and fixedHit(x, y) then
        favRestore(idx, todayStr(), nil, true)
        return
    end
    if c and c >= 1 and r then
        local list = favLoad()
        local it = list[idx]
        if it then
            local d = colDate(c)
            insertAt(d, math.max(1, r), {
                date = d, name = it.name, text = it.text, src = 'user', theme = it.theme or 1,
            })
            writeAll()
            layout()
            autoGen()
            layout()
        end
    end
    if favOpen then favRender() end
    SKIN:Bang('!UpdateMeter', '*')
    SKIN:Bang('!Redraw')
end

-- ”“º¸Õœ∂Ø◊‹»Îø⁄£∫±„«©∏¥÷∆ /  ’≤ÿ∏¥÷∆ ∂˛—°“ª
function dragMouseR(x, y)
    if COPY and COPY.idx then dragCopy(x, y); return end
    if FAVUI and FAVUI.favCopy then dragFavCopy(x, y); return end
end

function dropMouseR(x, y)
    if COPY and COPY.idx then dropCopy(x, y); return end
    if FAVUI and FAVUI.favCopy then dropFavCopy(x, y); return end
end

local FAV_FX_MODE = 'led' -- 'led' = 7x7 rounded cell pulse; 'rings' = legacy FavPulse rings

function favLedPulse()
    SKIN:Bang('!SetVariable', 'FLedStep', '0')
    SKIN:Bang('!CommandMeasure', 'FLedTimer', 'Stop 1')
    SKIN:Bang('!UpdateMeasureGroup', 'FLedCalc')
    SKIN:Bang('!UpdateMeter', 'FavLed')
    SKIN:Bang('!Redraw')
    SKIN:Bang('!CommandMeasure', 'FLedTimer', 'Execute 1')
end

function favPulse()
    if FAV_FX_MODE == 'led' then
        favLedPulse()
        return
    end
    FAVP.t = 0
    for i = 1, 2 do SKIN:Bang('!ShowMeter', 'FavPulse' .. i) end
end

function favToggle()
    favPulse()
    favOpen = not favOpen
    if favOpen then
        hide('FixedBar'); hide('FixedBarThumb'); hide('FixedBarUp'); hide('FixedBarDown'); hide('FixedHover')
    else
        fixedPaint()
        show('FixedHover')
    end
    if favOpen then
        FAVUI.ui = 'fav'
        FAVUI.hover = -1
        FAVUI.skipUntil = os.clock() + 0.35
        -- ’⁄’÷µ≤≤ª◊°œ¬≤„√¸÷–£® µ≤‚£©£¨”√ ToolTipHidden Õ≥“ªπÿµÙµ◊≤„Ã· æ
        favTipsHidden(true)
        favDimTop(true)
        hoverIdx = -1
        if swMetersExist() then for k = 1, 4 do hide('Sw_' .. k) end end
        hide('SelRing')
        favRender()
    else
        FAVUI.ui = 'normal'
        FAVUI.drag = nil
        hideGhost(); hide('DropHint')
        newZoneReset()
        favTipsHidden(false)
        favDimTop(false)
        leaveFav()
        favHideAll()
        SKIN:Bang('!Redraw')
    end
end

function favClose()
    FAVUI.drag = nil
    hideGhost(); hide('DropHint')
    favDimTop(false)
    newZoneReset()
    favTipsHidden(false)
    favOpen = false
    FAVUI.hover = -1
    FAVUI.ui = 'normal'
    leaveFav()
    favHideAll()
    fixedPaint()
    show('FixedHover')
    SKIN:Bang('!Redraw')
end



-- Ω¯∂»ÃıÕœ∂Ø£∫∞¥œ¬º«∆µ„£¨Õœ∂Ø∞¥œÒÀÿªªÀ„≥…–– ˝£®≤Œøº nbdock µƒ slotPx Àº¬∑£©
function favBarDown(y)
    if not favOpen then return end
    local g = FAVUI.bar
    if not g then return end
    FAVUI.barDrag = true
    FAVUI.barStartY = tonumber(y) or 0
    FAVUI.barStartScroll = tonumber(FAVUI.scroll) or 0
    SKIN:Bang('!CommandMeasure', 'MeasureMouse', 'Start')
end

function favBarMove(y)
    if not FAVUI.barDrag then return end
    local g = FAVUI.bar
    local list = favLoad()
    local maxScroll = math.max(0, #list - FAV_PER)
    local travel = (g and (g.h - g.thumbH)) or 1
    if travel < 1 then travel = 1 end
    local dy = (tonumber(y) or 0) - (FAVUI.barStartY or 0)
    local target = (FAVUI.barStartScroll or 0) + dy * maxScroll / travel
    FAVUI.scroll = clamp(math.floor(target + 0.5), 0, maxScroll)
    FAVUI.hover = -1
    favRender()
end

function favBarEnd()
    if not FAVUI.barDrag then return end
    FAVUI.barDrag = false
    SKIN:Bang('!CommandMeasure', 'MeasureMouse', 'Stop')
end

-- µ„πÏµ¿£∫∞¥µ„ª˜Œª÷√ªªÀ„Ω¯∂»£®∂‘”¶ nbdock µƒ jump£©
function favBarJump(y)
    if not favOpen then return end
    local g = FAVUI.bar
    if not g then return end
    local list = favLoad()
    local maxScroll = math.max(0, #list - FAV_PER)
    if maxScroll <= 0 then return end
    local rel = ((tonumber(y) or 0) - g.y - g.thumbH / 2) / math.max(1, g.h - g.thumbH)
    FAVUI.scroll = clamp(math.floor(rel * maxScroll + 0.5), 0, maxScroll)
    FAVUI.hover = -1
    favRender()
end

-- πˆ∂Ø£∫d Œ™–– ˝£®’˝ ˝œÚœ¬£©
function favScrollBy(d)
    if not favOpen or FAVUI.drag then return end
    local list = favLoad()
    local maxScroll = math.max(0, #list - FAV_PER)
    FAVUI.scroll = clamp((tonumber(FAVUI.scroll) or 0) + (tonumber(d) or 0), 0, maxScroll)
    FAVUI.hover = -1
    favRender()
end

-- πˆ¬÷»Îø⁄£®ini ¿Ô∞Û∂®£©
function favWheel(d)
    favScrollBy((tonumber(d) or 0) * 1)
end

-- ’˚“≥∑≠£®±£¡Ù °¯®ã£©
function favPageBy(d)
    favScrollBy((tonumber(d) or 0) * FAV_PER)
end



function favAdd(i)
    i = tonumber(i)
    if not i or not notes[i] then return false end
    local list = favLoad()
    if #list >= FAV_MAX then
        SKIN:Bang('!Log', ' ’≤ÿø‚“—¬˙£®' .. FAV_MAX .. '£©', 'Notice')
        return false
    end
    local n = notes[i]
    list[#list + 1] = { name = n.name, text = n.text, theme = n.theme or 1, img = n.img, at = todayStr() }
    favWrite(list)
    table.remove(notes, i)
    count = #notes
    writeAll()
    layout()
    if favOpen then favRender() end
    return true
end

function favDelete(idx)
    idx = tonumber(idx)
    local list = favLoad()
    if not idx or not list[idx] then return end
    local it = list[idx]
    -- …æ≥˝«∞¡Ù“ª∑›ªÿ ’º«¬º£¨ ÷ŒÛªπƒ‹¿Ãªÿ¿¥
    local f = favFile()
    if f then
        local delPath = f:gsub('favorites%.txt$', 'favorites_deleted.txt')
        local fd = io.open(delPath, 'ab')
        if fd then
            fd:write(os.date('%Y-%m-%d %H:%M:%S') .. '\t' .. it.name .. '\t' .. it.text .. '\t' .. tostring(it.theme or 1) .. '\r\n')
            fd:close()
        end
    end
    table.remove(list, idx)
    favWrite(list)
    favRender()
end

function favRestore(idx, date, row, pin, pinSlot)
    idx = tonumber(idx)
    local list = favLoad()
    if not idx or not list[idx] then return end
    local it = table.remove(list, idx)
    date = date or todayStr()
    local note = { date = date, name = it.name, text = it.text, src = 'user',
        theme = it.theme or 1, img = it.img, pin = pin or nil }
    if pin then
        insertPinnedAt(pinSlot or 1, note)
    -- ÷∏∂®¡Àƒø±Í∏ÒæÕ”√ insertAt£¨∫ÕÕœø®∆¨¬‰µ„“ª÷¬
    elseif row then
        insertAt(date, tonumber(row) or 1, note)
    else
        local ins = #notes + 1
        for i = 1, #notes do
            if (notes[i].date or '') > date then ins = i break end
        end
        table.insert(notes, ins, note)
    end
    count = #notes
    favWrite(list)
    writeAll()
    layout()
    favRender()
end

function favClick(n)
    if (FAVUI.drag) then return end
    if FAVUI.justDropped and os.clock() - FAVUI.justDropped < 0.4 then return end
    local idx = FAVUI.scroll + (tonumber(n) or 0) + 1
    favRestore(idx)
end



-- ===== …≠ø’µ∫«©µΩµº»Î£®2026-11-27 ª÷∏¥£ª‘¥Œƒº˛ GB18030£¨∂¡◊÷Ω⁄–¥◊÷Ω⁄Õ¨±‡¬Î£©=====
function signImport()
    if not BOOTED or count == 0 then return end
    ensureToday()
    local f = io.open(resPath('skland_sign.txt'), 'rb')
    if not f then return end
    local d = f:read('*a'); f:close()
    if not d then return end
    local day = d:match('#date%s*(%d%d%d%d%-%d%d%-%d%d)')
    if day ~= todayStr() then return end
    local body
    local awards = d:match('"awards"%s*:%s*%[(.-)%]')
    if awards then
        local list = {}
        for item in awards:gmatch('"(.-)"') do list[#list + 1] = item end
        if #list > 0 then body = '«©µΩ£∫' .. table.concat(list, '°¢') end
    end
    if not body then
        if d:find('"already"%s*:%s*true') or d:find('“—«©µΩ') or d:find('“—«©') then
            body = 'ΩÒ»’“—«©£®÷Æ«∞«©π˝¡À£©'
        else
            body = '«©µΩÕÍ≥…'
        end
    end
    for i = 1, count do
        local nn = notes[i]
        if nn and nn.name == '…≠ø’µ∫' and nn.date == day then
            if nn.text ~= body then
                nn.text = body
                writeAll(); layout()
            end
            return
        end
    end
    notes[#notes + 1] = { date = day, name = '…≠ø’µ∫', text = body, src = 'user', theme = 3 }
    count = #notes
    writeAll(); layout()
end
-- ===== ◊”ƒ£øÈº”‘ÿ£®2026-11-27 ≤∑÷£ªInitialize  ± SKIN “—◊¢»Î£©=====
-- …˙≥…ÀƒÃ◊÷˜Ã‚µƒ—’…´±‰¡ø£∫ThemeN_Dark / ThemeN_Light / ThemeN_Head
-- ÷µ¿¥◊‘ THEMES µƒ accent£®ø…±ª theme-colors.inc ∏≤∏«£©
function buildThemeVars()
    for i = 1, 4 do
        -- ÷±Ω”∂¡ theme-colors.inc µƒ CardNAccent£®–¬Àƒ…´£©£¨∂¯≤ª « THEMES µƒ”≤±‡¬Î
        local accent = tostring(SKIN:GetVariable('Card' .. i .. 'Accent', ''))
        if accent == '' then
            local th = THEMES[i]
            accent = th and th.accent or ''
        end
        if accent ~= '' then
            local r, g, b = accent:match('(%d+),%s*(%d+),%s*(%d+)')
            if r then
                local hex = rgbToHex(tonumber(r), tonumber(g), tonumber(b))
                if i == 1 then
                    -- «øµ˜…´ = µ⁄“ªÃ◊÷˜Ã‚…´µƒª•≤π…´£®◊‘∂Ø≈……˙£¨≤ª∂¿¡¢–¥À¿£©
                    -- SKIN:Bang('!SetVariable', 'Accent', compRgb(hex))  -- «øµ˜…´∏ƒŒ™ theme-colors.inc ∂¿¡¢≈‰÷√
                end
                SKIN:Bang('!SetVariable', 'Theme' .. i .. '_Dark', hexToRgbStr(darken(hex, 0.45), 200))
                SKIN:Bang('!SetVariable', 'Theme' .. i .. '_Light', hexToRgbStr(lighten(hex, 0.2), 255))
                SKIN:Bang('!SetVariable', 'Theme' .. i .. '_Head', hexToRgbStr(adjustContrast(hex, 1.35), 235))
                SKIN:Bang('!SetVariable', 'Theme' .. i .. '_Base', hex)
            end
        end
    end
end
function Initialize()
    local _base = SKIN:GetVariable('@')

    local env = getfenv(1)   -- Note.lua µƒ chunk ª∑æ≥£®≤ª « _G£©
    local function loadsub(name)
        local chunk = loadfile(_base .. name)
        if chunk then
            setfenv(chunk, env)   -- ◊”ƒ£øÈ”Î Note.lua π≤”√Õ¨“ªª∑æ≥£®π≤œÌ layout/notes/IMG_OK µ»£©
            pcall(chunk)
        end
    end
    loadsub('Note_Anime.lua')
    loadsub('Note_Img.lua')
    loadsub('Note_Quick.lua')
    loadsub('Note_Picker.lua')
    buildThemeVars()   -- …˙≥…—’…´±‰¡ø
end


-- ===== NewZone hover conveyor: only while pointer is over the zone/text =====
-- StrokeDashOffset must be part of the Shape string for Rainmeter to rebuild the geometry.
local function zoneAnimRender()
    local m = SKIN:GetMeter('NewZone')
    if not m then return end
    local ok, sh = pcall(function() return m:GetOption('Shape') end)
    if not ok or not sh or sh == '' then return end
    sh = tostring(sh):gsub('%s*|%s*StrokeDashOffset%s+[%-%d%.]+', '')
    setOpt('NewZone', 'Shape', sh .. ' | StrokeDashOffset ' .. string.format('%.4f', zoneAnimOffset))
    SKIN:Bang('!UpdateMeter', 'NewZone')
    SKIN:Bang('!Redraw')
end

function zoneHover(which, on)
    which = tostring(which or '')
    if which ~= 'zone' and which ~= 'text' then return end
    on = (on == true or on == 'true' or on == '1')
    if zoneHoverBits[which] == on then return end
    zoneHoverBits[which] = on
    zoneAnimOn = zoneHoverBits.zone or zoneHoverBits.text
    if zoneAnimOn then zoneAnimRender() end
end

function Update()
    if not zoneAnimOn then return end
    local w = (lastZone and lastZone.w) or 160
    local h = (lastZone and lastZone.h) or 40
    local per = zoneDashPeriod(w, h)
    -- positive StrokeDashOffset moves dashes backwards along the path; decrement + wrap
    -- around one dash period to get a seamless clockwise conveyor.
    zoneAnimOffset = zoneAnimOffset - ZONE_ANIM_STEP
    if zoneAnimOffset < 0 then zoneAnimOffset = zoneAnimOffset + per end
    if zoneAnimOffset >= per then zoneAnimOffset = zoneAnimOffset % per end
    zoneAnimRender()
end


-- ===== Background easter egg: fixed anchor grid + 3-slot concurrent LED fireworks =====
local BGLED_ANCHORS = {}
local BGLED_SLOTS = { {}, {}, {} }

function bgLedLayout(w, h)
    BGLED_ANCHORS = {}
    local step = 20
    local half = step / 2
    local j = 0
    local y = half
    while y <= h do
        local i = 0
        local x = half
        while x <= w do
            BGLED_ANCHORS[#BGLED_ANCHORS + 1] = { x = x, y = y, ci = ((i + 2 * j) % 4) + 1 }
            i = i + 1
            x = x + step
        end
        j = j + 1
        y = y + step
    end
end

function bgLedClick(mx, my)
    mx, my = tonumber(mx), tonumber(my)
    if not mx or not my or #BGLED_ANCHORS == 0 then return end
    if boardLocked() then return end
    if dragIdx and dragIdx >= 1 then return end
    if pending then return end
    local best, bd = nil, nil
    for _, a in ipairs(BGLED_ANCHORS) do
        local dx, dy = a.x - mx, a.y - my
        local d = dx * dx + dy * dy
        if not bd or d < bd then best, bd = a, d end
    end
    if not best then return end
    local frames = tonumber(SKIN:GetVariable('BgLedFrames')) or 42
    local slot = 0
    for s = 1, 3 do
        local st = tonumber(SKIN:GetVariable('BgLed' .. s .. 'Step')) or 999
        local sl = BGLED_SLOTS[s]
        if st < frames and sl.x == best.x and sl.y == best.y then slot = s; break end
    end
    if slot == 0 then
        for s = 1, 3 do
            local st = tonumber(SKIN:GetVariable('BgLed' .. s .. 'Step')) or 999
            if st >= frames then slot = s; break end
        end
    end
    if slot == 0 then
        local maxStep = -1
        for s = 1, 3 do
            local st = tonumber(SKIN:GetVariable('BgLed' .. s .. 'Step')) or 999
            if st > maxStep then maxStep = st; slot = s end
        end
    end
    BGLED_SLOTS[slot].x = best.x
    BGLED_SLOTS[slot].y = best.y
    local color = SKIN:GetVariable('Card' .. best.ci .. 'Accent') or SKIN:GetVariable('Accent') or '245,201,123'
    local core = color
    local rs, gs, bs = color:match('(%d+),(%d+),(%d+)')
    if rs then
        local r, g, b = tonumber(rs), tonumber(gs), tonumber(bs)
        core = string.format('%d,%d,%d',
            math.floor(r + (255 - r) * 0.55 + 0.5),
            math.floor(g + (255 - g) * 0.55 + 0.5),
            math.floor(b + (255 - b) * 0.55 + 0.5))
    end
    local p = 'BgLed' .. slot
    SKIN:Bang('!SetVariable', p .. 'Color', color)
    SKIN:Bang('!SetVariable', p .. 'CoreColor', core)
    SKIN:Bang('!SetVariable', p .. 'X', tostring(math.floor(best.x - 68 + 0.5)))
    SKIN:Bang('!SetVariable', p .. 'Y', tostring(math.floor(best.y - 68 + 0.5)))
    SKIN:Bang('!SetVariable', p .. 'Step', '0')
    SKIN:Bang('!CommandMeasure', p .. 'Timer', 'Stop 1')
    SKIN:Bang('!UpdateMeasureGroup', 'BgLedCalc')
    SKIN:Bang('!UpdateMeter', p)
    SKIN:Bang('!Redraw')
    SKIN:Bang('!CommandMeasure', p .. 'Timer', 'Execute 1')
end
