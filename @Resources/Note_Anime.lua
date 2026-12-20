-- Note_Anime.lua — 番剧模块（2026-11-27 从 Note.lua 拆出）
-- 依赖全局：resPath / readFileRaw / ANIME / BOOTED / count / notes / writeAll / layout / todayStr / clean

local function animePath() return resPath('anime.txt') end

function animeEnabled()
    local d = readFileRaw(resPath('autonote.txt'))
    if not d then return false end
    if d:find('anime%s*=%s*0') then return false end
    return true
end

local function animeDate()
    local d = readFileRaw(animePath())
    if not d then return nil end
    return d:match('#date%s*(%d%d%d%d%-%d%d%-%d%d)')
end

function animeRun()
    SKIN:Bang('["wscript.exe" "#@#run_hidden.vbs" "#@#anime.ps1"]')
    ANIME.waiting = true
    ANIME.lastRun = os.time()
end

function animeImport()
    -- 便签还没加载完就导入，会把整个文件写成 1 条（2026-10-28 的事故）
    if not BOOTED or count == 0 then return end
    ensureToday()
    local d = readFileRaw(animePath())
    if not d then return end
    local list = {}
    for line in d:gmatch('[^\r\n]+') do
        if not line:match('^#') then
            local tt, title = line:match('^([^\t]+)\t(.+)$')
            if tt and title then list[#list + 1] = string.format('%-5s', tt) .. title end
        end
    end
    if #list == 0 then return end
    local shown = {}
    for i = 1, math.min(4, #list) do shown[#shown + 1] = list[i] end
    local body = table.concat(shown, ' ｜ ')
    if #list > 4 then body = body .. ' ｜ 等 ' .. #list .. ' 部' end

    local today = todayStr()
    for i = 1, count do
        if notes[i].name == '今日番剧' and notes[i].date == today then
            notes[i].text = body
            notes[i].theme = 3
            writeAll(); layout()
            return
        end
    end
    notes[#notes + 1] = { date = today, name = '今日番剧', text = body, src = 'user', theme = 3 }
    count = #notes
    writeAll(); layout()
end

function animeTick()
    if not BOOTED then return end
    if not animeEnabled() then return end
    local today = todayStr()
    -- 今天抓到了但便签还没生成（或丢了）：导入
    if animeDate() == today then
        local has = false
        for i = 1, #notes do
            local nn = notes[i]
            if nn and nn.name == '今日番剧' and nn.date == today then has = true end
        end
        if not has then
            ANIME.imported = today
            ANIME.waiting = false
            animeImport()
            return
        end
    end
    if ANIME.waiting then
        if animeDate() == today then
            ANIME.waiting = false
            animeImport()
        elseif os.time() - ANIME.lastRun > 60 then
            ANIME.waiting = false           -- 超时放弃，等下次刷新
        end
        return
    end
    if animeDate() ~= today then animeRun() end
end

