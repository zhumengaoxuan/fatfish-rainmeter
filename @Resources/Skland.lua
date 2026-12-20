-- Skland daily check-in bridge (optional, local-only)
-- The actual API call lives outside the public skin. To enable it, create
-- @Resources\skland.local.txt (git-ignored, not shipped) with two lines:
--   PYW=<full path to pythonw.exe>
--   SCRIPT=<full path to skland_sign.pyw>
-- Optional ENABLED=1/0 lets the settings page switch it off; missing = on.
-- Missing or incomplete config makes tick() a silent no-op.
local function resPath(f)
    return SKIN:GetVariable('CURRENTPATH') .. '@Resources\\' .. f
end

local function readLocalConfig()
    local f = io.open(resPath('skland.local.txt'), 'rb')
    if not f then return nil end
    local d = f:read('*a'); f:close()
    if not d then return nil end
    local py = d:match('PYW%s*=%s*([^\r\n]+)')
    local sc = d:match('SCRIPT%s*=%s*([^\r\n]+)')
    if py and sc then
        py = py:gsub('^%s+', ''):gsub('%s+$', '')
        sc = sc:gsub('^%s+', ''):gsub('%s+$', '')
        if py ~= '' and sc ~= '' then
            -- ENABLED=0 turns the feature off; a missing key keeps old setups on.
            local en = d:match('ENABLED%s*=%s*([01])')
            return py, sc, (en ~= '0')
        end
    end
    return nil
end

function tick()
    local PYW, SCRIPT, ENABLED = readLocalConfig()
    if not PYW or ENABLED == false then return end
    local today = os.date('%Y-%m-%d')
    local f = io.open(resPath('skland_sign.txt'), 'rb')
    local done = false
    if f then
        local d = f:read('*a')
        f:close()
        if d and d:find(today, 1, true) then done = true end
    end
    if done then
        -- Note.lua dedupes this; calling every tick is cheap and survives refresh.
        SKIN:Bang('!CommandMeasure', 'NoteLua', 'signImport()')
        return
    end
    SKIN:Bang('["' .. PYW .. '" "' .. SCRIPT .. '"]')
end