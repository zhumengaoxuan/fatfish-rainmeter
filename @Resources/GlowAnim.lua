-- FatFishNote glow animation (ASCII only: Rainmeter reads Lua in the ANSI code page).
-- TitleGlow: breathe ImageAlpha 80..255 over ~2.4 s.
-- Clock: four baked digit PNG meters, swapped when os.date("%H:%M") changes.

local STEP_PERIOD = 75
local LOW = 80
local HIGH = 255
local step = 0
local lastHM = nil
local digitMeters = { 'ClockDigit0', 'ClockDigit1', 'ClockDigit2', 'ClockDigit3' }

local function setClock(hm)
    local ch = { hm:sub(1, 1), hm:sub(2, 2), hm:sub(4, 4), hm:sub(5, 5) }
    for i = 1, 4 do
        SKIN:Bang('!SetOption', digitMeters[i], 'ImageName', SKIN:GetVariable('CURRENTPATH') .. '@Resources\\glow\\digit_' .. ch[i] .. '.png')
        SKIN:Bang('!UpdateMeter', digitMeters[i])
    end
end

function Initialize()
    step = 0
    lastHM = nil
end

function Update()
    step = step + 1
    if step == 1 then
        lastHM = os.date('%H:%M')
        setClock(lastHM)
    elseif step % 30 == 0 then
        local hm = os.date('%H:%M')
        if hm ~= lastHM then
            lastHM = hm
            setClock(hm)
            SKIN:Bang('!Redraw')
        end
    end
    if step % 3 == 0 then
        local phase = (step % STEP_PERIOD) / STEP_PERIOD * 2 * math.pi
        local k = (1 - math.cos(phase)) / 2
        local alpha = math.floor(LOW + (HIGH - LOW) * k + 0.5)
        SKIN:Bang('!SetOption', 'TitleGlow', 'ImageAlpha', tostring(alpha))
        SKIN:Bang('!UpdateMeter', 'TitleGlow')
        SKIN:Bang('!Redraw')
    end
end
