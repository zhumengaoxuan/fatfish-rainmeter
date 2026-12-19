-- Note_Quick.lua — 热键快记（2026-11-27 从 Note.lua 拆出）
-- 依赖全局：hide / show / setOpt / metrics / rnd / scale / notes / todayStr / writeAll / layout / theme / clean

local QUICK = { target = 'today' }

local QUICK_Z_SAVED = -2

local function quickClose()
    hide('QuickBox')
    hide('QuickHint')
    SKIN:Bang('!ZPos', tostring(QUICK_Z_SAVED))
    SKIN:Bang('!Redraw')
end

function quickOpen(where)
    if not BOOTED then return end
    QUICK.target = (where == 'pin') and 'pin' or 'today'
    QUICK.guardUntil = os.clock() + 1.6   -- 抢前台期间忽略失焦事件
    local margin, cardW, gapX, header = metrics()
    local w = rnd(baseW(cols) * scale) - margin * 2
    local bh = rnd(baseH(rows) * scale)
    local y = math.floor((bh - rnd(36 * scale)) / 2)
    setOpt('QuickBox', 'W', w)
    setOpt('QuickBox', 'X', margin)
    setOpt('QuickBox', 'Y', y)
    setOpt('QuickHint', 'X', margin + rnd(4 * scale))
    setOpt('QuickHint', 'Y', y - rnd(17 * scale))
    setOpt('QuickHint', 'Text', (QUICK.target == 'pin' and '记到 常驻区' or '记到 今天')
        .. '　·　回车保存　Esc 取消')
    SKIN:Bang('!ZPos', '1')                 -- 输入时整块皮肤置顶
    -- 热键是从别的应用里按下的，前置激活才能收键盘
    SKIN:Bang('["wscript.exe" "#@#run_hidden.vbs" "#@#focus.ps1"]')
    SKIN:Bang('!UpdateMeter', 'QuickBox')
    SKIN:Bang('!UpdateMeter', 'QuickHint')
    SKIN:Bang('!Redraw')
    -- 等 focus.ps1 把前台抢过来、进程退出之后再显示，否则 TextEdit 会被失焦事件关掉
    SKIN:Bang('!CommandMeasure', 'QuickFocus', 'Execute 1')
end

function quickDismiss()
    -- 抢前台/建进程期间会掉一次焦点，这段时间不要关框
    if os.clock() < (QUICK.guardUntil or 0) then
        SKIN:Bang('!CommandMeasure', 'QuickFocus', 'Execute 1')
        return
    end
    quickClose()
end

function quickSubmit(txt)
    txt = clean(tostring(txt or ''))
    quickClose()
    if txt == '' then SKIN:Bang('!Redraw'); return end
    local today = todayStr()
    if QUICK.target == 'pin' then
        -- 插到常驻区最前面
        table.insert(notes, 1, { date = today, name = '快记', text = txt, src = 'user', theme = theme, pin = true })
    else
        notes[#notes + 1] = { date = today, name = '快记', text = txt, src = 'user', theme = theme }
    end
    count = #notes
    writeAll()
    layout()
    SKIN:Bang('!Redraw')
end
