-- Note_Picker.lua — 贴图选择器（2026-11-27 从 Note.lua 拆出）
-- 依赖全局：resDir / clean / notes / THEMES / rnd / scale / setOpt / writeAll / layout / AUTO / SCROLL / noteSoftBreak / autoReset / clamp

function uiStatePath() return resDir() .. 'ui_state.txt' end
function closeImgPicker()
    local f = io.open(uiStatePath(), 'wb')
    if f then f:write('#open 0\r\n'); f:close() end
    SKIN:Bang('!DeactivateConfig', 'FatFishNote\\imgpicker')
end
function pickResultPath() return resDir() .. 'imgpick_result.txt' end

function pickImgStart(i)
    if cardClicksLocked and cardClicksLocked() then return end
    i = tonumber(i)
    if not i or not notes[i] then return end
    -- 已经为这张便签打开了选择器：右键同一张 = 关闭
    do
        local d0 = readFile(uiStatePath()) or ''
        local op = d0:match('#open%s+(%d+)')
        local cur = d0:match('#imgpick%s+(%d+)')
        if op == '1' and tonumber(cur) == i then
            closeImgPicker()
            return
        end
    end
    local mx, my = 0, 0
    local card = SKIN:GetMeter('Card' .. (i - 1))
    if card then
        mx = (card:GetX() or 0) + rnd(240 * scale) + rnd(36 * scale)
        my = (card:GetY() or 0) + rnd(24 * scale)
    end
    local sw = tonumber(SKIN:GetVariable('screenW')) or 1920
    local sh = tonumber(SKIN:GetVariable('screenH')) or 1080
    if mx + 290 > sw then mx = math.max(0, (card and card:GetX() or 0) - 292) end
    if my + 140 > sh then my = math.max(0, sh - 150) end

    local f = io.open(uiStatePath(), 'wb')
    if f then
        f:write('#open 1\r\n#imgpick ' .. i .. '\r\n#name ' .. clean(notes[i].name)
            .. '\r\n#pos ' .. rnd(mx) .. ' ' .. rnd(my) .. '\r\n#img ' .. (notes[i].img or '-') .. '\r\n#theme ' .. (tonumber(notes[i].theme) or 1) .. '\r\n#locked ' .. (notes[i].locked and '1' or '0')
            .. '\r\n#src ' .. (notes[i].src or 'user') .. '\r\n#sw1 ' .. THEMES[1].accent .. '\r\n#sw2 ' .. THEMES[2].accent
            .. '\r\n#sw3 ' .. THEMES[3].accent .. '\r\n#sw4 ' .. THEMES[4].accent .. '\r\n')
        f:close()
    end

    SKIN:Bang('!ActivateConfig', 'FatFishNote\\imgpicker', 'imgpicker.ini')
    SKIN:Bang('!Refresh', 'FatFishNote\\imgpicker')
    SKIN:Bang('!Log', '打开贴图选择：' .. i .. ' ' .. clean(notes[i].name), 'Notice')
end

-- 面板改动后清掉该卡的滚动状态，避免正文被滚出蒙版
function resetScrollFor(i)
    i = tonumber(i)
    if not i or not notes[i] then return end
    local m = i - 1
    -- 先让它自己复位（会把双段文本还原成单段）
    if AUTO.seg and AUTO.m == m then autoReset() end
    SCROLL[notes[i]] = nil
    -- 兜底：无论之前是什么状态，都把文本和 Y 拉回正常
    local disp = notes[i].text
    if notes[i].name == '今日番剧' then disp = disp:gsub(' ｜ ', '#CRLF#') end
    setOpt('Text' .. m, 'Text', noteSoftBreak(disp))
    setOpt('Text' .. m, 'Y', rnd(40 * scale) - (rnd(26 * scale) + 1))
    SKIN:Bang('!UpdateMeter', 'Text' .. m)
end

function imgPickTick()
    local f = io.open(pickResultPath(), 'rb')
    if not f then return end
    local d = f:read('*a'); f:close()
    os.remove(pickResultPath())
    local i, val = tostring(d or ''):match('^(%d+)\t([^\r\n]*)')
    i = tonumber(i)
    if not i or not notes[i] then return end
    if val ~= 'lock:0' and notes[i].src == 'auto' then notes[i].locked = true end
    if val == 'lock:1' then
        notes[i].locked = true
        writeAll(); layout()
        SKIN:Bang('!Log', '已锁定：' .. i, 'Notice')
        return
    end
    if val == 'lock:0' then
        notes[i].locked = nil
        writeAll(); layout()
        SKIN:Bang('!Log', '已解锁：' .. i, 'Notice')
        return
    end
    local k = val:match('^theme:(%d+)$')
    if k then
        notes[i].theme = clamp(tonumber(k) or 1, 1, 4)
    else
        local imgv = val:match('^img:(.+)$') or val
        notes[i].img = (imgv ~= '' and imgv ~= '-' and imgv) or nil
    end
    resetScrollFor(i)
    writeAll()
    layout()
    SKIN:Bang('!Log', '面板已设置：' .. i .. ' -> ' .. tostring(val), 'Notice')
end
