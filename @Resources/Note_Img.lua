-- Note_Img.lua — 贴图基础函数（2026-11-27 从 Note.lua 拆出）
-- 依赖全局：IMG_LIST / IMG_OK

function imgDir()
    return SKIN:GetVariable('CURRENTPATH') .. '@Resources\\img\\'
end

function imgReload()
    local dir = imgDir()
    local f = io.open(dir .. 'list.txt', 'rb')
    if not f then
        SKIN:Bang('!Log', '贴图列表不存在，使用内置 12 张', 'Notice')
        return
    end
    local names = {}
    for line in f:read('*a'):gmatch('[^\r\n]+') do
        local n = line:match('^%s*(.-)%s*$')
        if n ~= '' and n ~= 'NOTICE' then names[#names + 1] = n end
    end
    f:close()
    if #names > 0 then
        IMG_LIST = names
        SKIN:Bang('!Log', '贴图列表 ' .. #names .. ' 张', 'Notice')
    end
end

function imgScan()
    SKIN:Bang('["wscript.exe" "#@#run_hidden.vbs" "#@#img.ps1"]')
    SKIN:Bang('!CommandMeasure', 'ImgScanTimer', 'Execute 1')
    SKIN:Bang('!Log', '开始扫描贴图目录', 'Notice')
end

function imgAvailable(name)
    if not name or name == '' then return nil end
    local cached = IMG_OK[name]
    if cached ~= nil then if cached then return name else return nil end end
    local f = io.open((SKIN:GetVariable('CURRENTPATH') .. '@Resources\\img\\' .. name .. '.png'), 'rb')
    if f then f:close(); IMG_OK[name] = true; return name end
    IMG_OK[name] = false
    SKIN:Bang('!Log', '插图缺失，已忽略：' .. name, 'Warning')
    return nil
end

