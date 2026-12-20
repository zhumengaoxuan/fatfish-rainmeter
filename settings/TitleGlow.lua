-- FatFishNote settings title glow (ASCII only: Rainmeter reads Lua as ANSI).
-- Same breathing sequence as the board title in @Resources\GlowAnim.lua:
--   alpha = LOW + (HIGH-LOW) * (1 - cos(phase)) / 2, LOW=80 HIGH=255
--   phase advances over 75 steps; the board takes ~2.4s per cycle.
-- Settings Update=100ms, 3.75 phase steps per tick yields ~2.25s with the measured settings tick (~115ms); the board measures ~2.25s too.
local LOW, HIGH = 80, 255
local STEPS = 75
local ADVANCE = 3.75
local step = 0.0
local last = -1

function Initialize()
    step = 0.0
    last = -1
end

function Update()
    local phase = (step % STEPS) / STEPS * 2 * math.pi
    local k = (1 - math.cos(phase)) / 2
    local alpha = math.floor(LOW + (HIGH - LOW) * k + 0.5)
    step = (step + ADVANCE) % STEPS
    if alpha ~= last then
        last = alpha
        SKIN:Bang('!SetOption', 'TitleGlow', 'ImageAlpha', tostring(alpha))
        SKIN:Bang('!UpdateMeter', 'TitleGlow')
        SKIN:Bang('!Redraw')
    end
end
